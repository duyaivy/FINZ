# Issue #74 — Docker, CI, phát hành phiên bản và Coolify

- Issue: https://github.com/duyaivy/FINZ/issues/74
- Agent / ngày thực hiện: Codex, 2026-12-27.
- Nhánh: `ai/issue-74-infra-01-p1-docker-compose-ci-cd-semantic-release-v-coo`, sử dụng worktree riêng.
- Kết quả tổng thể: **PASS** đối với phần triển khai và CI của mã nguồn. Cấu hình, triển khai production và phát hành thực tế trên `main`: **NOT RUN**. Không merge hoặc triển khai production.
- Ngôn ngữ: báo cáo được dịch sang tiếng Việt theo yêu cầu; giữ nguyên lệnh, SHA, kết quả và các giới hạn của bằng chứng gốc.

## Tiêu chí nghiệm thu

| Tiêu chí | Trạng thái | Bằng chứng |
| --- | --- | --- |
| Compose hợp lệ; API kết nối PostgreSQL; healthcheck và lưu trữ bền vững hoạt động | PASS | Docker build và smoke test thực tế trả mã 0; kết nối JDBC thành công; HTTP báo UP; dữ liệu vẫn còn sau khi khởi động lại PostgreSQL |
| CI cho API/Admin/Mobile/Docker chạy khi mở hoặc cập nhật PR | PASS | Mở PR kích hoạt lượt 52103574921; đẩy bản sửa kích hoạt lại lượt 52103819026; cả 5 job và kiểm tra tổng hợp đều PASS |
| CI lỗi thì không phát hành; chỉ phát hành commit hợp lệ trên main | PASS | Job release phụ thuộc kiểm tra tổng hợp, từ chối job lỗi/bị bỏ qua/bị hủy; chỉ chạy khi push main; cơ chế chặn cục bộ từ chối sự kiện PR. Phát hành thực tế trên main: NOT RUN |
| Tag theo SemVer, không ghi đè, release notes truy vết được commit | PASS | 9 kiểm thử phát hành, gồm Git repo thực với tag có sẵn, chạy lại, tăng patch/minor/major và ghi chú có liên kết commit; không tạo tag trên remote |
| Cấu hình secrets và phê duyệt Coolify; không tự động triển khai production | PASS | Workflow chạy thủ công từ main; kiểm tra người phê duyệt, CI và commit SHA chính xác; từ chối auto-deploy. Thiết lập và triển khai thực tế: NOT RUN |
| PR template có nội dung review và evidence | PASS | Đã review `.github/PULL_REQUEST_TEMPLATE.md`; mô tả PR sử dụng các mục tương ứng |
| Có tài liệu và báo cáo bằng chứng trung thực | PASS | `docs/development-and-release.md`, báo cáo này và kế hoạch thực hiện |
| Không commit secrets, sửa nghiệp vụ, merge hoặc triển khai production | PASS | Review từng đường dẫn trong diff; chỉ thay đổi cấu hình chạy/build, công cụ, tài liệu và định dạng widget test; không gửi yêu cầu tới production |

## Kiến trúc ban đầu và Graphify

Backend Java 21 / Spring Boot 4.2.1 là modular monolith, đã có Actuator và Modulith JPA; chạy trực tiếp ở local và kiểm thử dùng H2. Admin React/Vite có lệnh npm lint/build nhưng chưa có script test/typecheck. Mobile Flutter 3.50.4 / Dart 3.14.4 có widget test. Trước Issue chưa có Docker, Compose, workflow CI, cấu hình phát hành hoặc PR template. Không thay đổi nghiệp vụ hay ranh giới module. Issue #69 phụ trách QA tổng thể cho MVP và vẫn được giữ mở.

Các truy vấn đã chạy trong worktree đang sử dụng:

- `graphify query "Docker Compose CI release Coolify architecture modules" --graph graphify-out/graph.json --depth 1 --budget 2000`: định vị tài liệu kiến trúc và tổng quan module Admin; thông tin cấu hình được đối chiếu với manifest và mã nguồn thực tế.
- `graphify query "FinzApp main.dart" --graph graphify-out/graph.json --depth 1 --budget 800`: định vị khung ứng dụng Flutter; lỗi định dạng nằm trong widget test.
- Trước khi tìm hiểu mã nguồn ban đầu: `graphify query "issue.py inspect run_gh GitHub workflow" --graph graphify-out/graph.json`.

Đã đọc thực tế: `docs/architecture.md`, `docs/modules.md`, `apps/api/pom.xml`, `application.yml`, kiểm thử JUnit context/Modulith, `apps/admin/package.json`, `apps/mobile/pubspec.yaml`, widget test, script kiểm tra và các chính sách hiện có. Graph được dựng hoàn toàn cục bộ bằng trích xuất xác định; đã kiểm tra tính toàn vẹn, hash mã nguồn và phạm vi các ứng dụng FINZ. Lần dựng đầu: 79 tệp, 522 node / 600 edge; bản sau khi hoàn tất triển khai: 529 node / 609 edge. Bản dịch làm thay đổi các tiêu đề tài liệu nên graph được tái tạo theo nội dung mới; kết quả kiểm tra riêng của bản dịch được ghi ở phần cập nhật bên dưới.

## Kế hoạch và triển khai

[Kế hoạch thực hiện](../plans/issue-74.md). Hoàn thành ba giai đoạn có phụ thuộc trên cùng một nhánh riêng: Docker/PR template; CI/phát hành; Coolify/tài liệu. Profile database production kiểm tra schema đã được chuẩn bị; chỉ Compose local bật Hibernate update để tạo bảng Modulith ban đầu. Healthcheck sử dụng trạng thái JDBC tổng hợp của Actuator. Container chạy bằng người dùng không phải root; API local chỉ bind localhost và database không công khai cổng ra host.

Phát hành dùng `@semantic-release/core` 1.0.0 chính thức, khóa phiên bản dependency, khai báo rõ plugin phân tích commit, tạo ghi chú và GitHub; sử dụng Node 26.13.0. Chọn core để loại bỏ dependency xuất bản npm không dùng đến: bản thử semantic-release 25 ban đầu có 26 cảnh báo audit; bộ dependency cuối báo 0 lỗ hổng. Dry run thực tế nạp đầy đủ plugin dùng cho phát hành rồi bỏ qua việc phát hành trên nhánh feature. Không đẩy release hoặc tag. Quy trình Coolify thủ công dùng GET để xác minh commit đã ghim và auto-deploy đã tắt, sau đó mới cho phép POST có xác thực; kiểm tra điều kiện trước và sau bước phê duyệt môi trường. Không sử dụng thông tin truy cập production hoặc gửi yêu cầu tới production trong quá trình thực hiện.

## Kiểm chứng

Các lệnh dưới đây chạy tại thư mục gốc worktree riêng, trừ khi cột lệnh ghi thư mục khác. Log gốc được giữ cục bộ; trích đoạn và liên kết CI trong báo cáo cung cấp bằng chứng để người review kiểm tra lại.

| Kiểm tra | Trạng thái | Lệnh / thư mục làm việc | Mã thoát | Bằng chứng thực tế |
| --- | --- | --- | --- | --- |
| API trước thay đổi | PASS | `bash .ai/scripts/check.sh api` | 0 | test và verify PASS; 2 kiểm thử JUnit, gồm kiểm tra ranh giới Spring Modulith |
| Admin trước thay đổi | PASS | `bash .ai/scripts/check.sh admin` | 0 | npm ci, oxlint và Vite build PASS |
| Mobile trước thay đổi | FAIL | `bash .ai/scripts/check.sh mobile` | 1 | Kiểm tra định dạng báo `Changed test/widget_test.dart`; analyze, widget test và build APK đều đạt |
| API sau thay đổi | PASS | `bash .ai/scripts/check.sh api` | 0 | test và verify PASS sau khi thêm driver/profile PostgreSQL |
| Mobile sau thay đổi | PASS | `bash .ai/scripts/check.sh mobile` | 0 | dependencies/analyze/format/test/build đều PASS; widget test chỉ được chỉnh định dạng |
| Docker — bước RED | FAIL | `POSTGRES_PASSWORD=<local> COMPOSE_PROJECT_NAME=finz74 API_PORT=18074 bash scripts/compose-smoke.sh` | 1 | JDBC đã kết nối PostgreSQL 17.11; khởi động lỗi do chế độ validate phát hiện thiếu bảng event_publication |
| Docker — bước GREEN | PASS | Cùng lệnh smoke phía trên, sau khi chỉ bật tạo schema ban đầu cho local | 0 | `PASS: API/database healthy; PostgreSQL data survives restart` |
| Phát hành — bước RED | FAIL | `node --test tools/release/release.test.mjs` | 1 | Trước triển khai, báo ERR_MODULE_NOT_FOUND cho release.config.mjs |
| Kiểm thử commit/cấu hình phát hành | PASS | Node 26.13: `node --test release.test.mjs`, tại `tools/release` | 0 | 6 trường hợp: fix tăng patch, feat tăng minor, breaking tăng major, docs/chore không phát hành, cấu hình main/plugin/tag tường minh |
| Dry run chương trình phát hành ban đầu | FAIL | `node release.mjs --dry-run`, tại `tools/release` | 1 | Core yêu cầu context.options; đã sửa chương trình gọi theo API context/config công khai |
| Dry run chương trình phát hành sau sửa | PASS | Node 26.13: `node release.mjs --dry-run`, tại `tools/release` | 0 | Nhánh feature khác main nên không xuất bản phiên bản mới; đã nạp toàn bộ plugin GitHub |
| Release notes và chạy lặp với Git local | PASS | Node 26.13: `node --test release.test.mjs`, tại `tools/release` | 0 | 9/9 PASS: liên kết commit, chặn PR, dry run/chạy lại với bare remote cục bộ, giữ nguyên tag có sẵn |
| Audit dependency phát hành | PASS | `npm audit --audit-level=moderate`, tại `tools/release` | 0 | `found 0 vulnerabilities` trên 180 package |
| Triển khai — bước RED | FAIL | `python3 -m unittest discover -s .ai/tests -p test_deploy.py -v` | 1 | Trước triển khai chưa có module kiểm tra điều kiện |
| Workflow/guard/triển khai — bước GREEN | PASS | `bash .ai/scripts/check.sh workflow` | 0 | 14 kiểm thử Python OK; cú pháp shell và khoảng trắng PASS |
| Cú pháp GitHub Actions | PASS | `/tmp/finz74-actionlint/actionlint -shellcheck= .github/workflows/*.yml` | 0 | Không có lỗi; chưa cài tích hợp shellcheck, cú pháp bash được kiểm tra riêng |
| Unit test/typecheck Admin | NOT RUN | Chưa cấu hình script | — | Package npm chỉ có lint/build; không thay đổi hành vi ứng dụng |
| Bộ lint/integration API riêng | NOT RUN | Chưa cấu hình bộ kiểm tra riêng | — | Đã chạy bộ JUnit/H2 và smoke test PostgreSQL thực tế qua Docker |
| CI mã nguồn trên GitHub | PASS | `gh run view 52103819026`, PR #75 | 0 | Cả 5 job và kiểm tra tổng hợp thành công tại c22d951; release được bỏ qua đúng thiết kế |
| Cấu hình, phê duyệt và triển khai production thực tế | NOT RUN | Cần người vận hành thiết lập thủ công | — | Chưa cung cấp secrets/quyền truy cập Coolify và chưa kích hoạt production |
| Phát hành thực tế trên main | NOT RUN | Workflow chỉ dành cho main | — | Không merge hoặc xuất bản main trong Issue này |
| Tái tạo graph và kiểm tra độ bao phủ | PASS | `bash .ai/scripts/graph.sh` | 0 | Lần đầu 79 tệp / 522 node / 600 edge; tính toàn vẹn, hash và phạm vi đều PASS; thư viện sửa 5 trường dữ liệu, không loại node/edge |
| Review toàn bộ diff độc lập | PASS | Reviewer Superpowers độc lập và tác giả kiểm tra diff/bảo mật/module/API | 0 | Hai vấn đề quan trọng về phê duyệt được tái hiện RED rồi sửa GREEN: cấm admin bỏ qua và gắn phê duyệt với SHA ban đầu; truy vấn main có xác thực hỗ trợ repo riêng tư |

## Các tệp thay đổi

- `apps/api/Dockerfile`, `.dockerignore`, `pom.xml`, `application-postgres.yml`: container và cấu hình database khi chạy ứng dụng.
- `compose.yaml`, `.env.example`, `scripts/compose-smoke.sh`: database local và kiểm tra thực tế healthcheck/lưu trữ dữ liệu.
- `.github/PULL_REQUEST_TEMPLATE.md`, `workflows/ci.yml`, `deploy-production.yml`: chuẩn review, kiểm chứng, phát hành sau CI và triển khai thủ công có phê duyệt.
- `scripts/verify-deploy.py`, `.ai/tests/test_deploy.py`: kiểm tra điều kiện theo nguyên tắc thiếu bằng chứng thì chặn, cùng bộ kiểm thử.
- `tools/release/package.json`, `package-lock.json`, `release.config.mjs`, `release.mjs`, `release.test.mjs`: khóa dependency của công cụ SemVer, chương trình phát hành và kiểm thử.
- `apps/mobile/test/widget_test.dart`: chỉ định dạng lại theo kiểm tra sẵn có.
- `README.md`, `docs/architecture.md`, `docs/development-and-release.md`, `.ai/plans/issue-74.md`, báo cáo này: hướng dẫn vận hành và bằng chứng review.
- `graphify-out/graph.json`, `GRAPH_REPORT.md`, `coverage.json`: graph cục bộ đã được review.

## Kết quả review

Reviewer độc lập đã đọc toàn bộ thay đổi được theo dõi và tệp mới. Phát hiện hai vấn đề quan trọng: cho phép quản trị viên bỏ qua phê duyệt và tag có thể trỏ tới commit khác sau thời gian chờ phê duyệt. Cả hai được tái hiện bằng kiểm thử thất bại rồi sửa; toàn bộ 14 kiểm thử Python đạt. Bước kiểm tra ban đầu xuất SHA, tên job phê duyệt hiển thị SHA đó và bước triển khai bắt buộc dùng đúng SHA. Trường can_admins_bypass thiếu hoặc bằng true đều bị từ chối. Vấn đề truy vấn repo riêng tư được xử lý bằng GitHub API có token đúng phạm vi. Tác giả đã kiểm tra ranh giới API/module, thông tin xác thực, dependency, cấu hình và toàn bộ diff. Không sửa nghiệp vụ. Người quản trị vẫn phải cấu hình môi trường production và migration database; thiếu bảo vệ hoặc quyền đọc thì workflow chặn. Không tuyên bố đã triển khai production thành công.

## Commit, PR và CI

- SHA mã nguồn đã kiểm thử: `c22d951f0f4cba3fafe0c0d64f833e9612e06027`, thay thế a3c2ab0; bộ workflow/Python, kiểm thử phát hành với nhánh mặc định master và toàn bộ CI trên GitHub đều PASS.
- Commit evidence được thực hiện riêng; xem lịch sử PR để biết SHA. Không ghi SHA của chính commit chứa báo cáo vào báo cáo đó.
- PR: https://github.com/duyaivy/FINZ/pull/75
- CI mã nguồn: [lượt 52103819026](https://github.com/duyaivy/FINZ/actions/runs/52103819026), SHA `c22d951f0f4cba3fafe0c0d64f833e9612e06027`: **PASS**. API, Admin, Mobile, Docker, tooling và kiểm tra tổng hợp đều thành công; release bị bỏ qua do sự kiện PR.
- Lượt ban đầu [52103574921](https://github.com/duyaivy/FINZ/actions/runs/52103574921), a3c2ab0: tooling **FAIL**; API/Admin/Docker **PASS**; Mobile bị hủy khi đẩy bản sửa; toàn lượt bị hủy. Log lỗi: `fatal: couldn't find remote ref HEAD`. Bare remote tạm kế thừa nhánh mặc định master của runner. Đã tái hiện RED bằng `GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=init.defaultBranch GIT_CONFIG_VALUE_0=master`; chỉ định `--initial-branch=main` sửa lỗi, 9/9 kiểm thử GREEN với cùng cấu hình đó. Không bỏ qua hoặc nới lỏng kiểm thử.
- CI của bản evidence tiếng Anh: [lượt 52104593337](https://github.com/duyaivy/FINZ/actions/runs/52104593337), SHA `9b41182d3cafa604768562ef258c36d24cdabbc2`: **PASS**, cả 5 job và kiểm tra tổng hợp thành công; release được bỏ qua.
- CI của commit bản dịch được ghi nhận trong mô tả PR sau khi push; không dùng kết quả CI cũ để khẳng định commit mới đã đạt.

## Cập nhật bản dịch tiếng Việt

Theo yêu cầu tiếp theo, dịch báo cáo evidence và mô tả PR sang tiếng Việt. Thay đổi trong repository chỉ gồm báo cáo và graph được tái tạo; không sửa mã nguồn, cấu hình workflow hoặc kiểm thử. Giữ nguyên trạng thái PASS/FAIL/BLOCKED/NOT RUN, lệnh và SHA của các lần kiểm chứng đã diễn ra. Các kết quả trong bảng phía trên là lịch sử triển khai, không phải tuyên bố chạy lại toàn bộ kiểm thử ứng dụng tại local cho bản dịch. Kiểm tra tài liệu, workflow và graph cho lần cập nhật này được thực hiện trước commit; trạng thái CI mới được cập nhật trong PR.

## Quy tắc ngôn ngữ trong repository

Theo yêu cầu tiếp theo, đã bổ sung quy tắc vào `AGENTS.md`, `.ai/GIT_POLICY.md` và
`.ai/REPORTING.md`: commit message (tiêu đề và nội dung) dùng tiếng Anh theo
Conventional Commits; tiêu đề PR dùng tiếng Anh để phù hợp với squash merge.
Nội dung evidence dùng tiếng Việt, kể cả phần sao chép vào PR. Đã chuyển mẫu
`.ai/templates/issue-report.md` sang tiếng Việt; giữ nguyên lệnh, đường dẫn, SHA,
log nguyên văn và các nhãn PASS/FAIL/BLOCKED/NOT RUN. Claude Code nạp `AGENTS.md`
qua `CLAUDE.md`, nên cùng áp dụng chính sách này. Không đổi lịch sử commit đã push.

Các commit do agent tạo cho Issue #74 trước cập nhật này đều đã dùng tiếng Anh.
Bản cập nhật chỉ sửa hướng dẫn, mẫu báo cáo, evidence và graph; không sửa nghiệp vụ
hoặc workflow CI. Các kiểm tra triển khai được ghi phía trên là kết quả lịch sử;
CI của commit quy tắc mới được ghi trong mô tả PR sau khi quan sát thực tế.

Kiểm tra riêng cho cập nhật quy tắc tại thư mục gốc worktree: `bash .ai/scripts/check.sh workflow`
trả mã 0, **PASS** (14 kiểm thử Python, cú pháp shell và khoảng trắng);
`bash .ai/scripts/graph.sh` và `python3 .ai/scripts/validate_graph.py` trả mã 0, **PASS**
(79 tệp, 531 node / 611 edge). Đối chiếu tài liệu xác nhận Codex/Claude dùng cùng
quy tắc, mẫu evidence tiếng Việt, các commit Issue hiện có dùng tiếng Anh và giữ
nguyên 31 trạng thái kiểm chứng/nghiệm thu gốc.

## Rủi ro và giới hạn còn lại

Chưa kiểm chứng phát hành hoặc triển khai production thực tế. Người quản trị phải thiết lập branch protection và người phê duyệt môi trường, với gói GitHub phù hợp; tệp trong repo không tự áp đặt được cài đặt phía máy chủ. Production cần migration schema trước khi khởi động vì profile chủ đích dùng validate. Admin chưa có test/typecheck; chưa có bộ API lint/integration hoặc mobile integration riêng. Quản trị viên Coolify cần giữ nguyên commit đã ghim và cấu hình trong lúc phê duyệt/triển khai; workflow không khóa dashboard. Volume của dự án Docker local finz74 được giữ lại; không xóa dữ liệu. Base image dùng tag phiên bản, chưa ghim digest; build có thể nhận bản vá bảo mật upstream. Các Action dùng tag phiên bản major, chưa ghim SHA.
