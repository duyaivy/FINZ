# Rà soát schema Learning v0.5 — Issue #81

Trạng thái: **đề xuất chờ BE/PO review**, chưa cho phép tạo migration Learning v0.5.
Audit tại baseline `d5b4995465fe868cc58b3fb6dcb8e23d8a92ad95`, Flyway V1–V4.
Nguồn nghiệp vụ là toàn bộ bảng Excel v0.5 nhúng trong
[Issue #81](https://github.com/duyaivy/FINZ/issues/81); learning rule `0.4`, game `W01.1`.
Các tên bảng/khóa bên dưới là thiết kế logic để review, chưa phải DDL hay contract đã duyệt.
Không có migration production, thay đổi migration cũ hoặc mở cờ tính năng trong thay đổi này.

## Nguồn thực tế và giới hạn

- [README database](README.md) xác nhận SQL được giao `finz_v2.0.0.sql` thay input DBML v4 còn thiếu. Không tìm thấy DBML trong danh mục tài liệu hiện tại; không khẳng định đã đối chiếu một DBML chưa được bàn giao.
- [V1](../../apps/api/src/main/resources/db/migration/V1__supplied_finz_schema.sql) giữ nguyên SQL tham chiếu: 24 bảng nghiệp vụ. V2 thêm check/index Identity; V3 thêm `event_publication` hạ tầng Modulith; V4 thêm `auth_challenges.failed_attempts`. `flyway_schema_history` là hạ tầng.
- [Cấu hình](../../apps/api/src/main/resources/application.yml) dùng Flyway, `clean-disabled: true`, Hibernate `validate`; không bật baseline tự động. DB không rỗng chưa có lịch sử Flyway cần đối soát riêng.
- [Module](../modules.md): catalog sở hữu học liệu; learning sở hữu tiến độ/quiz/M; identity sở hữu hồ sơ; personalization sở hữu quyết định gợi ý; simulation sở hữu game. Các module chỉ gọi API công khai, không dùng repository nội bộ của nhau.
- Source catalog/learning/personalization/simulation tại baseline chỉ có `package-info` và health controller. `LearningHealthController` chỉ phục vụ `/api/learning/health`; không có submit quiz, thưởng hay interval processing để audit như tính năng đã chạy.
- [Demo seed](../../apps/api/src/main/resources/db/demo/seed.sql) có một bài exercise, một quiz với một câu. Đây không phải kho A đủ 3 bài/30 họ độc lập và không được tự nâng thành bộ đề hợp lệ.
- #9 đang được xử lý riêng: đề xuất additive onboarding trên `users` và API hồ sơ. Không coi migration/chức năng của nhánh đó là đã có trong baseline này; cần đồng bộ số migration/field tại lúc review lại.

## Mapping schema hiện có sang mô hình 0.5

| Đích 0.5 | Baseline đang có | Khoảng thiếu / phương án review |
| --- | --- | --- |
| Stable lesson + `lesson_version` | `lessons.id` UUID riêng cho từng row, unique `(code,version)`, FK topic, video URL/duration giây/status | `id` hiện tại là row phiên bản, không phải định danh ổn định xuyên phiên bản. Đề xuất registry bài ổn định theo mapping code đã duyệt; version liên kết nguyên `lessons.id`, thêm video/quiz/rule pin, duration_ms, source_url và concept map. Không đổi FK cũ. |
| `variant` | Không có | Biến thể được phê duyệt gắn với lesson version, video version và duration; URL không là định danh nội dung. Một biến thể chính phải đủ 100%; không trộn A/B. |
| `video_progress` | `lesson_progress(user_id,lesson_id)` có watched_seconds, last_position_seconds, completion/date | Không có interval, variant, video_version, revision hoặc session seq. Giữ row cũ; relation mới theo đủ bộ pin; không suy ra các đoạn đã xem từ tổng giây/vị trí. |
| `lesson_progress` 0.5 | PK `(user_id,lesson_id)` trỏ row lesson, trạng thái và first completion | Thiếu stable lesson/version mapping, first/last_attempt, latest/best_score; completion cũ là video/exercise, trong 0.4 là lần submit hợp lệ đầu dù điểm thấp. Không ghi đè mốc cũ; lưu provenance và trạng thái semantics riêng. |
| `concept` | `topics.code`/`questions.topic_id` | Topic không phải concept. Cần mã chuỗi C01–C03 do PO giao, relation bài/concept, đúng một primary cho mỗi bài kho A, tập required/foundation được duyệt. Không suy ra concept từ topic/bee. |
| `question` / `family` | `questions.id` PK, FK quiz/topic, options JSONB, correct_option_id, unique `(quiz_id,sort_order)` | Chỉ có single choice; thiếu version/family/concept/difficulty/type/selection bounds/matching key. Tạo snapshot/version mới khi sửa; family không đổi khi chỉ thay tên/số. Không tự gán family độc lập cho câu cũ. |
| `quiz_pool` | `quizzes.id`, `(code,version)` unique, lesson FK nullable, type/status/pass threshold | Quiz version chưa mô tả main/reassess pools hoặc họ độc lập. Cần membership versioned, purpose main/reassess và phê duyệt; 2×5 họ/bài, không trùng họ giữa hai bộ. Practice dùng bộ đã nộp. |
| `attempt` / draft | `quiz_attempts(id,user_id,quiz_id,attempt_no,status,score,passed,started/submitted/evaluated_at)` | FK quiz pin được row nhưng thiếu pin lesson/variant/video/rule, request dedup, mode, revision, order, canonical payload/result snapshot. Không có unique một draft mở theo user+lesson version; ordinal unique không bảo đảm điều này. |
| `answer` | PK `(attempt_id,question_id)`, FK riêng attempt/question, selected_option_id/is_correct | Chưa có FK bảo đảm question thuộc quiz của attempt; comment không là constraint. Thiếu unknown vs unanswered, multiple/matching payload, concept/family/position snapshot. |
| `evidence` / M1 | Không có; topic chỉ trên question | Cần unique user/concept/family, first attempt/result, server_seq; tối đa 5 kết quả độc lập mới nhất, dưới 3 là null/insufficient. Lặp họ không thêm/cập nhật bằng chứng đầu. |
| `xp_ledger` | `user_bees(user_id,bee_type)` có tổng xp, level và rule-config FK | Tổng theo bee không cho biết bài/mã thưởng. Cần sổ riêng theo stable lesson và reward code XP01–03; không dùng `user_bees` làm ledger hoặc trộn game/Quest với Learning. |
| `badge` | Không có | Unique user/badge; mốc 1/3 bài ổn định khác nhau; không cấp XP từ badge. |
| `recommendation` | `rule_config_versions` có learning engine/config version; comment tính on demand | Không có decision/impression hoặc provenance. Cần catalog/config/profile version pin, trigger/rule/reason/actions, displayed/started/finished riêng. Response API chưa là impression. |
| `learning_event` | `event_publication` chỉ là hàng đợi listener Modulith | Không có domain event log/dedup/per-user order. Không dùng bảng hạ tầng thay ledger nghiệp vụ hoặc nguồn cấp XP từ client. |
| `reinforcement` | Không có | Cần reinforcement_id, source/resource/decision, started/finished; chỉ source recommended tăng cap khi start, tối đa 2 theo chu kỳ D2 cần PO xác nhận. Manual vẫn hợp lệ cho reassess, không tăng cap. |
| Learner Profile/onboarding | `users` có timezone, goals/topics JSONB, stage, daily_target_minutes, completion | Thiếu answers Q01–Q06 bản gốc, onboarding/rule version, profile revision, daily_time_code/effective_pace/auto_pace/week history và ordered goals semantics. #9 xử lý phần này; không suy ra M từ Q05 hay XP. |
| `card` / `review_state` | Không có | Phase review_enabled riêng; content version, lịch người học, review_id dedup/revision. Không ghi evidence/M/XP từ tự đánh giá thẻ. |
| Game `run_snapshot`, `action_ledger`, `application_evidence`, `return_context` | `simulation_sessions` có current/initial_state/row_version; `simulation_decisions` unique session+step/idempotency, scenario/version | Chưa có paused/W01 day/report/return, action ledger/obligations, request hash hay independent opportunity mapping. Không coi snapshot hiện tại là contract W01.1. Thiết kế riêng sau duyệt W01, mặc định simulation_enabled/adaptive tắt. |
| Quest / chi tiêu hiện có | quests/user_quests, budget_periods/purchase_checks/purchase_assessments/spending_entries | Giữ nguyên bảng, row, FK và lịch sử. Không triển khai Real Quest, không lấy số dư/thông tin giao dịch thật làm bằng chứng học. Không xóa gate/enum/FK cũ bằng migration Learning ngầm. |

## Quyết định định danh và version cần duyệt

Đề xuất thêm registry bài ổn định và map `legacy lessons.id → (stable lesson_id, version)`.
Cách này giữ mọi FK cũ nguyên vẹn, cho khóa thưởng xuyên version và không giả định UUID
row version 1 sẽ luôn tồn tại dưới vai trò registry. Phương án giữ nguyên `lessons` với
stable code làm khóa thưởng ít DDL hơn nhưng dễ sai khi đổi code/alias; BE/PO phải chọn
và chốt quy tắc code/merge/split trước migration. Đề xuất registry là lựa chọn kỹ thuật,
chưa phải quyết định được PO phê duyệt.

`lesson_id` trong các khóa đề xuất dưới đây là ID ổn định, `legacy_lesson_row_id` là UUID
cũ. Phiên bản học liệu, video, quiz/pool, câu hỏi và learning rule `0.4` độc lập.
Attempt lưu tất cả pin lúc tạo; thay URL cho cùng video_version không reset progress.
Thay nội dung thật tạo video_version mới, không sửa kết quả/đáp án cũ. `W01.1` chỉ là
game_rule_version của run, không dùng thay learning rule.

## Khóa, FK, check, revision và index đề xuất

Tất cả relation có `user_id` FK tới users; DTO lấy user từ session. FK quan trọng giữ
`NO ACTION/RESTRICT` khi xóa, ưu tiên archive. Dùng unique/composite FK để ràng buộc
ownership và đúng snapshot, không chỉ kiểm tra UUID riêng lẻ. Bảng dưới là proposal;
chưa có constraint v0.5 nào được tạo hoặc kiểm thử runtime.

| Relation logic | Keys / checks / FK | Index truy cập đề xuất |
| --- | --- | --- |
| stable lesson / version | PK lesson_id; unique approved code; PK `(lesson_id,version)`; unique legacy_lesson_row_id FK lessons.id; version>0, duration_ms>0 khi published; pin quiz/video/rule; publish validation L01 | topic/status/sort/id; một current published version theo policy PO |
| variant/video | PK `(lesson_id,version,variant_id,video_version)`; FK lesson_version; positive duration; immutable sau khi dùng | approved main variant theo lesson/version |
| concept / membership | PK concept_id chuỗi; FK membership `(lesson_id,version,concept_id)`; partial unique primary theo lesson version + kiểm tra đúng một khi publish; required/foundation là FK danh sách đã duyệt | concept→lesson và lesson→concept; không lưu danh sách không kiểm tra mã |
| question/family/pool | PK `(question_id,question_version)`; family FK, concept FK; allowed type single/multi/matching; options IDs unique và answer payload schema/type/bounds hợp lệ khi publish; membership unique pool/question và pool/family | lesson/version/purpose/status; family/concept; validate hai pool có 5 họ rời nhau khi publish trong khóa lesson |
| video_progress | unique `(user_id,lesson_id,version,variant_id,video_version)` FK variant; revision bigint>=0, duration đúng pin; normalized nonoverlapping intervals trong [0,duration], covered=sum union<=duration; last_position chỉ resume | PK phục vụ load; user/updated_at nếu sync; session stream index riêng |
| lesson_progress mới | PK `(user_id,lesson_id,version)` FK version; nullable scores [0,100]; first/last_attempt composite FK đúng user/version; first completion bất biến; best>=latest nếu cùng miền score | user/status; user/completed_local_date; stable lesson distinct completion |
| attempt / draft | PK attempt_id; unique `(user_id,request_id)`; partial unique `(user_id,lesson_id,version)` WHERE status=draft (không gồm mode); FK trọn version/variant/video/quiz pins; allowed mode; revision>=0; submitted result immutable | user/lesson/version/status; user/submitted_at/id; ordinal nếu giữ dùng khóa user/lesson |
| attempt_item / answer | attempt_item snapshot question version/order/family/concept; unique attempt/question và attempt/position; answer PK attempt/question FK attempt_item; answer_payload nullable cho unanswered, is_unknown riêng; server is_correct | attempt PK đủ đọc cả lượt; FK question version để chặn cross-pool |
| evidence | unique `(user_id,concept_id,family_id)`; composite FK first attempt/item thuộc user; first_result bất biến; unique user/server_seq (hoặc seq+position nếu một event chứa nhiều câu) | `(user_id,concept_id,server_seq DESC,position DESC)` lấy 5 mới nhất, không dựa client time |
| xp ledger | unique `(user_id,lesson_id,reward_code)` **không gồm version**; code XP01/02/03, amount=5 cho rule0.4; FK attempt cùng owner/lesson; awarded_at UTC; imported legacy cần provenance riêng đã duyệt | user/awarded_at/id; sum theo user; chỉ cộng số row INSERT thành công |
| badge | unique `(user_id,badge_code)`; code FIRST_LESSON/THREE_LESSONS, qualifying distinct stable lessons; no XP | user PK prefix đủ đọc |
| learner profile/order | PK user_id; revision và next_server_seq bigint>=0, timezone valid, rule/onboarding version; lock một hàng user để serialize | PK; tuần history unique user/week_start cho auto_pace |
| learning_event | PK event_id toàn cục; owner+normalized payload lưu để replay, unique `(user_id,server_seq)`; optional FKs same owner/version/attempt; UTC happened/received_at; client name allowlist, server-only event reject | user/server_seq; session_id/seq unique theo owner+session; pending processing theo status/next_retry |
| recommendation | PK decision_id; impression_id unique khi hiển thị (nếu nhiều lần hiển thị, relation impression riêng); pins catalog/config/profile/local_date; alternatives<=2, primary empty khi kho rỗng | user/created_at/id; trigger/source event dedup cho retry |
| reinforcement | PK reinforcement_id; unique owner/event_id; FK lesson/concept/resource snapshot + decision owned by user; finished>=started, finish requires start; recommended cap theo cycle đã chốt | user/lesson/cycle/source/start; không tăng khi chỉ impression |
| card/review phase | PK card_id/content_version; review_state PK user/card; review_id unique, revision>=0; due local date + timezone pin | user/due_date; review replay lookup |

Không mọi invariant JSON đều được PostgreSQL CHECK chứng minh. Interval normalization,
family independence, pool completeness và option/key shape cần validator server/publish
và test thật; những constraint chỉ ghi trong SQL COMMENT hiện tại không được coi là
đã enforce. Audit V1 không có partial unique active simulation session dù comment nói
có; các index `(code,version)` cũng không chặn hai version cùng published. Không sửa
các lỗi thiết kế đó trong lịch sử V1 hoặc thêm DDL ngoài phạm vi đã duyệt.

## Dedup, thứ tự và ranh giới giao dịch

1. Mọi ghi kiểm tra ownership trước khi trả dữ liệu replay; event/request ID trùng của
   tài khoản khác không được trả payload. So canonical payload do server chuẩn hóa:
   cùng ID+cùng nội dung trả kết quả đã lưu, khác nội dung trả conflict. ID dedup giữ
   cùng kết quả sau mất response; không dùng TTL ngắn hơn cửa sổ retry/historical audit.
2. Khóa learner row theo user, rồi khóa progress/attempt theo một thứ tự nhất quán.
   Lookup dedup trước khi so revision; trong khóa đọc lại để xử lý concurrent retry.
   Nếu INSERT unique conflict thì đọc kết quả committed, không áp dụng delta lần hai.
   Mọi failure rollback cả dedup record lẫn thay đổi; không để marker thành công mồ côi.
3. `revision` của draft/video/profile tăng khi ghi hợp lệ, dùng compare-and-set
   `WHERE revision=expected`. Stale trả 409, client tải bản mới; không âm thầm last-write-wins.
   Server không tin user_id, covered_ms, score, XP, mastery hoặc completion do client gửi.
4. Cấp `server_seq` bằng counter **theo user trong cùng transaction và cùng user lock**;
   không dùng client timestamp, client seq hay PostgreSQL sequence toàn cục như bằng
   chứng thứ tự commit. Session seq chỉ chống trùng/đảo thứ tự trong một session, không
   quyết định thứ tự M1 xuyên thiết bị. Một event có nhiều câu dùng position làm tie-break.
5. Progress transaction: kiểm tra bộ pin, event/session seq, normalize/union intervals,
   tính covered/missing trên server, update revision + log + completion event atomically.
   Hai thiết bị cùng video/version/variant hợp nhất; khác variant/version không hợp nhất.
   Không mở quiz do làm tròn phần trăm hoặc do last_position ở cuối video.
6. Create-attempt transaction: verify published snapshot và 100% main video; khóa user,
   tra request dedup và draft; cùng mode trả draft, khác mode 409 DRAFT_EXISTS. Main có
   5 câu; 3–5 chỉ khi legacy_quiz bật và được phê duyệt. Reassess phải có fresh set và
   điều kiện ôn hợp lệ; practice không thêm family evidence. Ghim toàn bộ snapshot.
7. Submit transaction: lock user→attempt; same payload của submitted trả saved result,
   khác payload 409 ATTEMPT_CLOSED. Kiểm tra đủ câu, không mã lạ/trùng, version và
   video pin; chấm server, ghi answers/result, progress first/latest/best, first-family
   evidence, M/profile revision, ledger XP01–03, badge, domain events/outbox atomically.
   XP02 dùng `correct_count*100 >= total*60`, XP03 dùng `>= total*80`; không so score
   đã làm tròn. Lần đầu hợp lệ dù 0 điểm vẫn completion+XP01. Lỗi ledger rollback nháp.
   Unique reward/family/badge là lớp bảo vệ cuối khi retry/concurrent khác attempt.
8. Kết quả submit đã commit không phụ thuộc gợi ý. Recommendation tính sau theo
   snapshot profile/catalog/config/local_date, durable retry từ event/outbox khi lỗi;
   response suggestions=null khi chưa tính được. Không rollback kết quả quiz vì lỗi
   recommendation, không phát lại xp_awarded khi chạy lại gợi ý.
9. Reinforcement start/finish khóa user, dedup event và ID, cap chỉ tăng start
   recommended; finish thiếu start bị từ chối. Review card transaction dedup review_id,
   CAS revision, cập nhật box/due/history, không XP/M. Game transaction là thiết kế riêng:
   ownership→action dedup→revision→ledger/snapshot/event cùng commit, không đưa ví vào M1.

## Learner Profile và phân phase

Onboarding giữ thứ tự Q04, daily_time_code riêng effective_pace; Q05 là khai báo,
không tự tạo M. B1/B2 đếm attempt hợp lệ khác ID. B3 active_ms khác B4 covered_ms;
không có mẫu số thì null. B5/B6 tính ngày thật tại timezone (mặc định Asia/Ho_Chi_Minh),
không lấy số ngày ảo của game. M1 chỉ quiz độc lập: 3–5 họ, ngưỡng <40/<70/>=70 trước
làm tròn; tập required/foundation trống/thiếu evidence trả null, không 0.

M2 giữ mục tiêu gốc, loại trùng lần đầu; thiếu thứ tự dùng A–F theo mapping đã duyệt.
M3 chỉ đổi nhịp khi auto_pace bật: hai tuần trọn liên tiếp cùng nhịp khác khai báo,
tuần rỗng ngắt chuỗi, đổi Q06 reset lịch sử xét nhịp. M5 tính inactivity trước ghi
hoạt động mới, nhắc chỉ với consent/flag/lịch phù hợp. Mapping Q01–Q06 và quy tắc RE/D2
chi tiết thuộc các Issue phụ thuộc, không bịa khi đầu vào chỉ nhắc mã quy tắc.

Kho A/1.0 trước. review_enabled, auto_pace, inactivity_prompt, simulation_enabled,
simulation_adaptive/1.1 mặc định tắt, cấu hình versioned. Real Quest/B7 không triển khai.
W01 chỉ bật khi PO duyệt, snapshot/action ledger/evidence/return_context có thiết kế
và test riêng. M4 dùng 5 cơ hội độc lập của run chính đã hoàn tất, loại unobserved,
replay/bỏ dở/lặp family+variant, ít nhất 2 review mới ưu tiên tối đa 2 tag; không nhập
vào M1 hoặc suy ra điểm tổng hợp từ một tuần. Tắt game giữ save và đường về học.

## Kế hoạch migration/backfill tương thích

1. **Chặn phát hành DDL đến khi review**: BE/PO ký quyết định ID ổn định, concept/family/
   asset/pool đã duyệt, reward legacy và contract. Dependency #2 đóng không cho phép
   sửa V1. Các phụ thuộc #8/#11/#13/#16/#64/#15 phải xác nhận đầu vào/owner, không suy
   trạng thái hoàn tất chỉ từ ticket này. Ghi số migration mới tại thời điểm implement,
   tránh va chạm #9; không đặt trước tên V5 trong audit.
2. **Preflight chỉ đọc trên bản sao có quyền**: backup DB và thử restore; kiểm kê checksum/
   Flyway history, phiên bản PostgreSQL/extensions, row counts, enum, FK/index/check,
   dirty data, normalized email/auth_version, duplicate code/version, published version,
   câu sai quiz/option, zero duration, orphan/concept/family chưa map, draft mở trùng.
   Kiểm kê user_bees XP/Quest/game để phân biệt reward0.3. Không truy cập dữ liệu thật
   hoặc log PII trong audit này. Nonempty không history phải reconcile riêng, không bật
   baseline-on-migrate hoặc `repair` để vượt qua lỗi.
3. **Expand sau duyệt**: thêm registry/mapping và relation mới nullable hoặc chưa được
   consumer đọc; không rename/drop cột cũ, không rewrite old migration. Backfill theo
   batch checkpoint/legacy primary key, idempotent unique mapping. Validate NOT VALID
   FK/check sau đối soát nếu cần giảm lock. Index lớn CONCURRENTLY cần migration riêng
   không transaction và kế hoạch cleanup invalid index/retry; không tuyên bố atomic cho
   loại đó. Chốt lock timeout/maintenance window từ số liệu trên bản sao.
4. **Lịch sử học liệu/quiz**: giữ UUID/rows/timestamps/raw answer/score/pass cũ nguyên vẹn.
   Bản import đánh dấu source legacy + rule không biết nếu thiếu; không tự gán 0.4.
   Map version chỉ từ dữ liệu được duyệt, không sửa đáp án cũ hoặc gán mới family cho
   số tiền đổi. Thiếu family/concept thì loại khỏi M mới và ghi thiếu dữ liệu; không
   backfill evidence giả. Phân biệt completion video cũ với submission completion mới.
5. **Video**: giây→ms bằng phép nhân bigint kiểm tra overflow chỉ cho duration/position
   có provenance. `watched_seconds=64,last_position=80` không chứng minh interval
   `[0,64000)`. Giữ lịch sử legacy, không đánh dấu 100% hay tự mở quiz mới. Video version
   mới phải xem đủ; URL thay nhưng nội dung cùng pin giữ progress. PO phải duyệt có
   grandfather quyền học cũ hay không và tách quyền đó khỏi coverage verified.
6. **Reward0.3 / no regrant**: snapshot tổng `user_bees.xp` và lịch sử trước cutover. Tổng
   bee không phân bổ được XP01–03 từng bài; **không tự chuyển tổng thành ledger0.4,
   không re-evaluate quiz cũ để cấp thưởng trong migration**. Nếu có ledger/provenance
   ngoài repo được bàn giao, đối soát mapping bài ổn định và entitlement từng code,
   import original amount/rule/source riêng, xác định code đã claim mà không cộng lại
   tổng. Legacy và rule0.4 không được chấm trộn trong một attempt.
7. **Thiếu attribution reward**: fail closed với eligibility hold theo phạm vi đã duyệt.
   Nếu chỉ biết aggregate theo user, chưa chứng minh được bài nào chưa nhận thì giữ
   quyền thưởng Learning của user cho phạm vi bài legacy đến khi đối soát, không đoán
   từ completed/passed. Bài mới chỉ cho thưởng khi chứng minh nằm ngoài legacy scope.
   PO phải duyệt các entitlement/hold, cách hiển thị tổng cũ + mới và release hold;
   không âm thầm giảm XP, không ghi giả XP01–03 amount=0 để chiếm khóa. Huy hiệu nhập
   từ completion distinct đã xác nhận, không cấp XP hoặc đoán ngày cấp.
8. **Legacy quiz**: cờ mặc định tắt. Quiz cũ 3–5 câu chỉ được tạo attempt legacy khi
   bật và mapping/answer key hợp lệ; quiz demo 1 câu không đạt. Historical display luôn
   giữ. 2/3 chỉ đạt XP02, 3/3 đạt XP02+03, 3/4 chỉ XP02, nhưng chỉ áp dụng attempt được
   phép theo rule đã ghim, không tự chạy thưởng cho lịch sử.
9. **Shadow/cutover**: so count/checksum lịch sử, tổng thưởng trước/sau (delta migration=0),
   orphan=0, mapping 1–1, M null đúng lúc, reward holds đầy đủ; chạy replay/concurrency/
   rollback trên DB fresh và populated clone. Chỉ chuyển reader/writer qua feature flag
   sau phê duyệt. Dual write nếu có phải trong cùng transaction hoặc durable outbox được
   đối soát; không chạy hai nguồn cấp XP song song. Giai đoạn contract/drop là Issue riêng.

## Rollback và vận hành

- V1–V4 giữ nguyên checksum, không downgrade bằng sửa/xóa history. Lỗi SQL transaction
  trên PostgreSQL rollback cả DDL/data của migration đó; sửa dữ liệu ở bản sao/qua quy
  trình có quyền rồi retry migration còn pending, không dùng `repair` che lỗi.
- Với expand chưa cutover: tắt flag, giữ relation mới để điều tra; reader cũ tiếp tục
  dùng schema cũ. Không DROP/CASCADE bảng production để rollback. Khi đã có dữ liệu
  mới không được giả định binary cũ đọc được; test compatibility và reconcile ledger
  trước rollback ứng dụng. Nếu bắt buộc restore backup thì PO/BE duyệt RPO/RTO và kế
  hoạch bù các event sau backup từ sổ đã đối soát, không replay reward tự động.
- Mỗi backfill lưu checkpoint/count/reject reason/cutover time, không PII/credential.
  So sánh tổng XP/account/content/attempt/answer/Quest/spend trước/sau; count không đủ,
  phải đối chiếu payload và FK. Chạy lại backfill phải delta0, rollback không mất lịch sử.
- DB test duy nhất là disposable; test tạo schema `issue81_<uuid>` và chỉ drop schema
  vừa tạo. Test không chạy Flyway clean/public schema drop. Suite ứng dụng hiện tại có
  truncate users nên vẫn phải dùng DB test riêng, không kết nối DB người dùng thật.

## Audit API mẫu so với OpenAPI/source hiện tại

Nguồn: [contract](../api/contract.md), [OpenAPI](../api/openapi.json), AuthController và
LearningHealthController. API nghiệp vụ mới dùng `/api/v1`, JSON camelCase, UUID string,
UTC RFC3339, DTO riêng reject unknown fields; giữ `/api/auth/**` và health. Các path
snake_case trong Excel chỉ là ví dụ nghiệp vụ, không tự xuất bản alias production.
Mọi mapping dưới đây đều **chờ review**, không chỉnh OpenAPI đang dùng trong audit này.

| Excel minh họa | Hiện có / chênh lệch phải review |
| --- | --- |
| GET `/lessons/{id}` (+return_id) | Chưa có operation. Cần quyết định `/api/v1/lessons/{lessonId}`, DTO pin/progress/missingRanges/quizAvailable, không trả question/key trước đủ video; returnId owned by user thuộc phase game. |
| POST `/lessons/{id}/progress` | Mock hiện là PUT `/api/v1/learning/lessons/{lessonId}/progress` với positionSeconds + completed do client gửi. Thiếu event/session/seq/version/variant/video pin/intervals/revision; không thể dùng DTO cũ để xác nhận completion an toàn. Chốt method/path và thay DTO trong Issue triển khai. |
| POST `/lessons/{id}/attempts` | Mock hiện POST `/api/v1/quizzes/{quizId}/attempts` nhận answers và trả score/explanations ngay. Mô hình đó gộp create+submit, không có attempt ID từ trước/draft/pins/idempotency. Chốt tách create/submit và transition mock với FE/MB. |
| PATCH `/attempts/{id}/draft` | Chưa có operation/schema revision/collision; cần owner + CAS, 409 stale. |
| POST `/attempts/{id}/submit` | Chưa có operation riêng. Cần full answers, normalized retry identity, stored result, 422 thiếu/mã lạ, 409 ATTEMPT_CLOSED, response mastery/XP/badge/suggestions nullable. |
| GET quiz trước submit | Mock GET `/api/v1/quizzes/{quizId}` chỉ single_choice với display radio/button/card. Thiếu video gate, attempt/pool pin và multi/matching. Giữ answer key bí mật trong cả lỗi/log; displayType không phải question type. |
| PUT `/me/onboarding`; GET `/me/learning` | Chưa có trong baseline OpenAPI. #9 đang xử lý riêng theo prefix `/api/v1`; không đổi Auth `/api/auth/me`, không đưa budget/financial data vào learning DTO. |
| GET `/learning/recommendations` | Chưa có. Cần RE15/decision/impression/profile+catalog+config pin, empty primary action hợp lệ; API trả dữ liệu không tự ghi shown. |
| POST `/reinforcements` | Chưa có. Cần event/reinforcement ID/source/decision, start/finish semantics và cap D2 được duyệt. |
| POST `/reviews/{card_id}` | Chưa có. Feature review_enabled riêng, reviewId/revision/result, saved replay, không XP/M. |
| POST `/learning/events` | Chưa có. Allowlist UI input, server-only quiz/XP/completion events từ transaction, user từ session, dedup/serverSeq. Không client event nào có quyền cấp thưởng. |
| POST `/game/runs` (main/replay); GET `/game/runs/{id}` | Chưa có. W01.1 phase riêng; requestId, owner, một active/paused run, 201 mới/200 reuse, replay pins/parent completed. Không suy từ simulation tables rằng endpoint đã hoạt động. |
| POST `/game/runs/{id}/actions` (gồm end_day) | Chưa có. actionId dedup trước revision; owner; delta server; atomic day/report; 409/422 semantics riêng. |
| POST `/game/runs/{id}/pause`, `/resume`; GET `/game/runs/{id}/report` | Chưa có. returnContext owner/revision/manual resume, report chưa complete trả 409; không phát lại transaction khi quay về. |

OpenAPI tại baseline có 13 operations: 9 Auth implemented và 4 Learning/Quiz
`x-implementation: proposed-review-required`. Các operation Learning mock hiện mô tả
response 400/401/403/404/409/500/503 nhưng chưa có 422 và các mã domain cụ thể nêu trên.
Error envelope `{code,message,correlationId,errors}` và `X-Correlation-ID` giữ nguyên;
không đổi toàn hệ thống sang một envelope khác để khớp ví dụ Excel. Các điểm contract
khác biệt cần BA/BE/FE/MB/PO review trước triển khai, không coi mock là nghiệm thu.

## Bằng chứng và ma trận kiểm thử

Test [LearningMigrationSafetyTests](../../apps/api/src/test/java/com/finz/identity/LearningMigrationSafetyTests.java)
khóa rõ target V1–V4, dùng PostgreSQL thật, độc lập Spring/public schema. Đây là test
characterization của baseline, không phải chứng minh thiết kế v0.5 được duyệt hoặc đã chạy.

| Kiểm tra | Trạng thái ở phạm vi audit | Kết quả / giới hạn |
| --- | --- | --- |
| Fresh PostgreSQL V1–V4, 24 bảng business + event registry | PASS | Focused suite PostgreSQL17.11, 5 tests, 0 failures/errors/skips; validate + migrate lại=0. |
| Populated V1→V4, retry | PASS | Snapshot tất cả 24 bảng giữ nguyên mọi row/cột cũ; V4 default failed_attempts=0. Fixture gồm account/auth/topic/video progress/3 câu/attempt/answers, aggregate17 XP, Quest, purchase/spending12000. Không sinh thưởng. |
| V2 lỗi giữa migration | PASS | auth_version=-1 làm check thứ ba lỗi; hai check đã thêm rollback, history chỉ V1, dữ liệu giữ nguyên; reconcile field rồi migrate3 thành công, không repair. |
| Nonempty chưa history | PASS | Flyway từ chối; sentinel giữ nguyên, không tạo users hoặc tự baseline. |
| Baseline PK/FK | PASS | Duplicate progress/answer/attempt ordinal trả SQLSTATE23505; orphan answer trả23503. Chưa chứng minh constraint v0.5. |
| TC13/17/36/37 interval union/cross device/version/variant | BLOCKED | Chưa có relation/service0.5, cần approved design + runtime tests. |
| TC22/23/27/34 submit retry/conflict/ledger rollback/concurrency | BLOCKED | Baseline chưa có ledger hoặc submit implementation. Test migration rollback không thay thế test submit rollback. |
| TC24 no regrant/version update; TC39 account isolation | BLOCKED | Legacy reward attribution/ID mapping chưa được duyệt; runtime Learning thiếu. |
| P26 review dedup; P48/49/50/60 game retry/revision/day/ownership | BLOCKED | Phase riêng, review/game schema và endpoints chưa triển khai/duyệt. |
| v0.5 fresh/populated expand/backfill/cutover/rollback | BLOCKED | Không tạo migration chưa review; cần chạy lại toàn ma trận trên DDL đã duyệt. |

Lệnh/mã thoát/full API lifecycle/graph và publication được ghi tại
[báo cáo Issue #81](../../.ai/reports/issue-81.md). Không có DB production được kiểm tra.

## Quyết định BE/PO còn mở

| Mã | Cần người review quyết định | Trạng thái |
| --- | --- | --- |
| D81-01 | Stable lesson registry vs stable code, mapping version/alias/merge, FK cũ | BLOCKED — BE/PO chưa duyệt |
| D81-02 | Concept/family/variant/video versions, L01/C01–03 và 30 câu kho A/answer keys/assets | BLOCKED — không tự bịa input thiếu |
| D81-03 | Provenance reward0.3, entitlement/hold scope, tổng cũ+mới, legacy completion/grandfather/video access | BLOCKED — bắt buộc trước backfill/cấp thưởng |
| D81-04 | RE15/D2 đầy đủ, phase flags, review/card và W01 boundary | BLOCKED — các Issue phụ thuộc/phê duyệt riêng |
| D81-05 | API path/method/DTO create vs submit/422/domain codes và FE/MB transition | BLOCKED — contract hiện là mock |
| D81-06 | DDL/index plan, backup/restore evidence, data cleanup, lock budget, migration number sau #9 | BLOCKED — BE review rồi mới implement |

Đã chuẩn bị proposal và self-review; root coordinator review kỹ thuật độc lập trước PR.
Review kỹ thuật của agent không thay thế phê duyệt BE/PO. Khi có phê duyệt ghi tên,
ngày, quyết định, bản thiết kế/migration SHA và bằng chứng PostgreSQL tương ứng trước
khi đổi trạng thái BLOCKED. Issue #81 chưa đạt toàn bộ nghiệm thu v0.5.
