# API Coverage — Student Menu

> Full coverage by default. Opt-outs are explicit, reasoned decisions. Scope is the authenticated Student Menu capabilities; it is not an inventory of unrelated backend APIs.

| capability | decision | reason |
|---|---|---|
| Read authenticated student profile (`GET /api/students/profile`) | INTEGRATE | Required for the Student Info destination and menu identity. |
| Read authenticated student's attendance (`GET /api/student-attendance`) | INTEGRATE | Required for Attendance; backend scopes student requests to authenticated identity. |
| Submit authenticated student leave/request (`POST /api/student-requests`) | INTEGRATE | Existing student-only endpoint; report success only from its confirmed response. |
| Read authenticated student's diary (`GET /api/diary/student`) | INTEGRATE | Existing student-only diary read. |
| Read student-visible PTM records/status (`GET /api/student-ptm`) | INTEGRATE | Existing reader scopes student records to class/section and returns status. |
| List/read published resources (`GET /api/school-resources[/:id]`) | INTEGRATE | Existing student-authorized reads support published resource display/details. |
| Publish/update/delete school resources (`POST/PUT/DELETE /api/school-resources`) | OPT-OUT | Backend restricts writes to admin/staff; student resource publication/upload is not authorized. |
| Read student exam results | OPT-OUT | No authenticated student exam-results endpoint was found. Keep destination explicitly unavailable. |
| Read individual student achievements | OPT-OUT | Available public school achievement content is not a student's personal awards; no student-specific endpoint was found. |
| Read student fee/payment/balance details | OPT-OUT | No authenticated student fee/payment endpoint was found. |
| Read personal student medical information | OPT-OUT | No student-authorized personal medical endpoint was found; medical event routes are admin-only. |
| Read uniform availability or submit an order | OPT-OUT | No verified student uniform/order endpoint was found. |

No endpoint is added or inferred by this matrix. Revisit an opt-out only after an authorized backend contract exists.
