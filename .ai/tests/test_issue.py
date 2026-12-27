import importlib.util
from pathlib import Path
import tempfile
import unittest
from concurrent.futures import ThreadPoolExecutor
from threading import Barrier


SPEC = importlib.util.spec_from_file_location("issue", Path(__file__).parents[1] / "scripts/issue.py")
issue = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(issue)


class IssueGuardTests(unittest.TestCase):
    def test_only_exact_finz_origin_is_allowed(self):
        for url in ("https://github.com/duyaivy/FINZ", "git@github.com:duyaivy/FINZ.git"):
            issue.validate_origin(url)
        for url in ("https://github.com/other/FINZ", "https://evil.test/duyaivy/FINZ",
                    "https://github.com/duyaivy/FINZ-extra", "https://user:secret@github.com/duyaivy/FINZ"):
            with self.assertRaises(ValueError):
                issue.validate_origin(url)

    def test_requires_open_assigned_issue_in_this_repo(self):
        data = {"number": 123, "html_url": "https://github.com/duyaivy/FINZ/issues/123",
                "state": "open", "assignees": [{"login": "duyaivy"}]}
        issue.validate_issue(data, 123, "duyaivy")
        for change in ({"assignees": []}, {"state": "closed"}, {"number": 124},
                       {"pull_request": {}}, {"html_url": "https://github.com/other/FINZ/issues/123"}):
            with self.assertRaises(ValueError):
                issue.validate_issue(data | change, 123, "duyaivy")

    def test_branch_is_safe_even_for_shell_text_and_unicode_titles(self):
        self.assertEqual(issue.branch_name(123, "$(touch bad); A `test`"), "ai/issue-123-touch-bad-a-test")
        self.assertEqual(issue.branch_name(123, "你好"), "ai/issue-123-task")
        with self.assertRaises(ValueError):
            issue.branch_name(0, "invalid")

    def test_lock_is_exclusive_and_requires_ownership_to_release(self):
        with tempfile.TemporaryDirectory() as directory:
            lock = Path(directory) / "issue-123.lock"
            token = issue.acquire_lock(lock, {"agent": "codex"})
            with self.assertRaises(FileExistsError):
                issue.acquire_lock(lock, {"agent": "claude"})
            with self.assertRaises(ValueError):
                issue.release_lock(lock, "wrong-owner")
            self.assertTrue(lock.exists())
            issue.release_lock(lock, token)
            self.assertFalse(lock.exists())

    def test_simultaneous_agents_have_exactly_one_winner(self):
        with tempfile.TemporaryDirectory() as directory:
            lock = Path(directory) / "issue-123.lock"
            barrier = Barrier(2)

            def claim(agent):
                barrier.wait()
                try:
                    return issue.acquire_lock(lock, {"agent": agent})
                except FileExistsError:
                    return None

            with ThreadPoolExecutor(max_workers=2) as pool:
                results = list(pool.map(claim, ("codex", "claude")))
            winners = [token for token in results if token]
            self.assertEqual(len(winners), 1)
            issue.release_lock(lock, winners[0])

    def test_publication_rejects_main_wrong_issue_wrong_owner_and_dirty_tree(self):
        branch = "ai/issue-123-health"
        metadata = {"branch": branch, "token": "owner"}
        issue.validate_publication(123, branch, metadata, "owner", "")
        for current, token, dirty in (("main", "owner", ""),
                                      ("ai/issue-124-health", "owner", ""),
                                      (branch, "other", ""), (branch, "owner", " M unrelated.txt")):
            with self.assertRaises(ValueError):
                issue.validate_publication(123, current, metadata, token, dirty)


if __name__ == "__main__":
    unittest.main()
