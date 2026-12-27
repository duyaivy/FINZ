import importlib.util
from pathlib import Path
import unittest

spec = importlib.util.spec_from_file_location('deploy', Path(__file__).parents[2] / 'scripts/verify-deploy.py')
deploy = importlib.util.module_from_spec(spec)
spec.loader.exec_module(deploy)


class DeployTests(unittest.TestCase):
    def test_requires_reviewers_and_prevents_self_approval(self):
        valid = {'can_admins_bypass': False, 'protection_rules': [{'type': 'required_reviewers', 'reviewers': [{'id': 1}], 'prevent_self_review': True}]}
        deploy.verify_environment(valid)
        for config in ({}, {'protection_rules': []}, {'protection_rules': [{'type': 'required_reviewers', 'reviewers': []}]},
                       {'protection_rules': [{'type': 'required_reviewers', 'reviewers': [{}], 'prevent_self_review': False}]}):
            with self.assertRaises(ValueError):
                deploy.verify_environment(config)

    def test_rejects_admin_approval_bypass(self):
        rules = [{'type': 'required_reviewers', 'reviewers': [{}], 'prevent_self_review': True}]
        for data in ({'protection_rules': rules}, {'protection_rules': rules, 'can_admins_bypass': True}):
            with self.assertRaises(ValueError):
                deploy.verify_environment(data)

    def test_approved_sha_cannot_change_during_approval(self):
        deploy.verify_release_sha('a' * 40, 'a' * 40)
        for sha, approved in [('b' * 40, 'a' * 40), ('a' * 40, ''), ('HEAD', 'HEAD')]:
            with self.assertRaises(ValueError):
                deploy.verify_release_sha(sha, approved)

    def test_requires_successful_push_ci_for_exact_sha(self):
        valid = {'head_sha': 'abc', 'event': 'push', 'head_branch': 'main', 'status': 'completed', 'conclusion': 'success'}
        deploy.verify_ci([valid], 'abc')
        for change in ({'head_sha': 'other'}, {'event': 'pull_request'}, {'head_branch': 'feature'},
                       {'conclusion': 'failure'}, {'status': 'in_progress'}, {'conclusion': 'cancelled'}):
            with self.assertRaises(ValueError):
                deploy.verify_ci([valid | change], 'abc')
        with self.assertRaises(ValueError):
            deploy.verify_ci([], 'abc')

    def test_requires_exact_immutable_coolify_commit_and_no_auto_deploy(self):
        valid = {'git_commit_sha': 'a' * 40, 'settings': {'is_auto_deploy_enabled': False}}
        deploy.verify_application(valid, 'a' * 40)
        for config in ({}, valid | {'git_commit_sha': 'HEAD'}, valid | {'git_commit_sha': 'b' * 40},
                       valid | {'settings': {'is_auto_deploy_enabled': True}}):
            with self.assertRaises(ValueError):
                deploy.verify_application(config, 'a' * 40)

    def test_url_rejects_http_credentials_query_and_wrong_path(self):
        self.assertEqual(deploy.verify_url('https://coolify.example/api/v1'), 'https://coolify.example/api/v1')
        for url in ('http://coolify.example/api/v1', 'https://user:secret@coolify.example/api/v1',
                    'https://coolify.example/api/v1?token=secret', 'https://coolify.example/other', ''):
            with self.assertRaises(ValueError):
                deploy.verify_url(url)

class DeploymentOrchestrationTests(unittest.TestCase):
    def test_wrong_ref_or_event_never_contacts_coolify(self):
        from unittest.mock import patch
        for ref, event in [('refs/heads/feature', 'workflow_dispatch'), ('refs/heads/main', 'push')]:
            with patch.dict(deploy.os.environ, {'GITHUB_REF': ref, 'GITHUB_EVENT_NAME': event}), \
                    patch.object(deploy, 'coolify') as request:
                with self.assertRaises(ValueError):
                    deploy.main()
                request.assert_not_called()

    def test_missing_approval_never_contacts_coolify(self):
        from unittest.mock import patch
        env = {'GITHUB_REF': 'refs/heads/main', 'GITHUB_EVENT_NAME': 'workflow_dispatch', 'RELEASE_TAG': 'v1.0.0'}
        with patch.dict(deploy.os.environ, env), patch.object(deploy, 'gh', side_effect=[{}, {}]), \
                patch.object(deploy.subprocess, 'check_output', return_value='a' * 40), \
                patch.object(deploy.subprocess, 'run'), patch.object(deploy, 'coolify') as request:
            with self.assertRaises(ValueError):
                deploy.main()
            request.assert_not_called()


if __name__ == '__main__':
    unittest.main()
