-- ============================================================
-- Moodle 자율강좌 데이터 조회 쿼리 모음
-- 대상: 자율강좌 정보, 수강신청, 주/회차 구조, 모듈 상세, 학생 참여
-- ============================================================


-- ============================================================
-- 1. 자율강좌 정보
-- ============================================================

-- 1-1. 전체 코스 목록 (카테고리 포함)
SELECT
    c.id                                        AS course_id,
    c.fullname                                  AS 코스명,
    c.shortname                                 AS 코스약칭,
    c.idnumber                                  AS 외부ID,
    cc.name                                     AS 카테고리명,
    c.format                                    AS 코스포맷,
    c.requested                                 AS 요청생성여부,
    c.visible                                   AS 표시여부,
    FROM_UNIXTIME(c.startdate)                  AS 시작일,
    CASE WHEN c.enddate > 0
         THEN FROM_UNIXTIME(c.enddate)
         ELSE NULL END                          AS 종료일,
    FROM_UNIXTIME(c.timecreated)                AS 생성일시,
    FROM_UNIXTIME(c.timemodified)               AS 수정일시
FROM mdl_course c
JOIN mdl_course_categories cc ON c.category = cc.id
WHERE c.id > 1  -- id=1은 사이트 홈(프론트페이지) 제외
ORDER BY cc.name, c.fullname;

-- 1-2. 자율강좌만 필터 (requested=1 또는 특정 카테고리)
-- ※ 실제 자율강좌 분류 기준에 맞게 WHERE 조건을 조정하세요
SELECT
    c.id                                        AS course_id,
    c.fullname                                  AS 코스명,
    c.shortname                                 AS 코스약칭,
    cc.name                                     AS 카테고리명,
    c.format                                    AS 코스포맷,
    FROM_UNIXTIME(c.startdate)                  AS 시작일,
    FROM_UNIXTIME(c.timecreated)                AS 생성일시
FROM mdl_course c
JOIN mdl_course_categories cc ON c.category = cc.id
WHERE c.id > 1
  AND (c.requested = 1 OR cc.name LIKE '%자율%')
ORDER BY c.timecreated DESC;


-- ============================================================
-- 2. 수강신청 정보
-- ============================================================

-- 2-1. 코스별 수강생 목록
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    c.fullname                                  AS 코스명,
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.firstname                                 AS 이름,
    u.lastname                                  AS 성,
    u.email                                     AS 이메일,
    e.enrol                                     AS 등록방법,
    CASE ue.status
         WHEN 0 THEN '활성'
         WHEN 1 THEN '정지'
         END                                    AS 등록상태,
    FROM_UNIXTIME(ue.timecreated)               AS 등록일시,
    CASE WHEN ue.timestart > 0
         THEN FROM_UNIXTIME(ue.timestart)
         ELSE NULL END                          AS 등록시작일,
    CASE WHEN ue.timeend > 0
         THEN FROM_UNIXTIME(ue.timeend)
         ELSE NULL END                          AS 등록종료일
FROM mdl_user_enrolments ue
JOIN mdl_enrol e        ON ue.enrolid = e.id
JOIN mdl_course c       ON e.courseid = c.id
JOIN mdl_user u         ON ue.userid = u.id
WHERE u.deleted = 0
ORDER BY c.id, u.lastname, u.firstname;

-- 2-2. 코스별 수강생 수 요약
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    c.fullname                                  AS 코스명,
    COUNT(DISTINCT ue.userid)                   AS 수강생수,
    e.enrol                                     AS 등록방법
FROM mdl_user_enrolments ue
JOIN mdl_enrol e        ON ue.enrolid = e.id
JOIN mdl_course c       ON e.courseid = c.id
JOIN mdl_user u         ON ue.userid = u.id
WHERE u.deleted = 0
  AND ue.status = 0
GROUP BY c.id, c.shortname, c.fullname, e.enrol
ORDER BY c.id;

-- 2-3. 역할별 사용자 목록 (학생/교수 구분)
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    r.shortname                                 AS 역할코드,
    r.name                                      AS 역할명
FROM mdl_role_assignments ra
JOIN mdl_context ctx    ON ra.contextid = ctx.id AND ctx.contextlevel = 50  -- 50=코스레벨
JOIN mdl_course c       ON ctx.instanceid = c.id
JOIN mdl_user u         ON ra.userid = u.id
JOIN mdl_role r         ON ra.roleid = r.id
WHERE u.deleted = 0
ORDER BY c.id, r.shortname, u.lastname;


-- ============================================================
-- 3. 주차/회차(모듈) 구조
-- ============================================================

-- 3-1. 코스별 섹션(주차) → 활동(회차) 전체 구조
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    c.format                                    AS 코스포맷,
    cs.section                                  AS 주차번호,
    COALESCE(cs.name,
             CONCAT(cs.section, '주차'))        AS 주차명,
    cs.visible                                  AS 주차표시여부,
    cm.id                                       AS cmid,
    m.name                                      AS 모듈타입,
    cm.instance                                 AS 모듈인스턴스ID,
    cm.visible                                  AS 활동표시여부,
    cm.indent                                   AS 들여쓰기,
    CASE cm.completion
         WHEN 0 THEN '추적안함'
         WHEN 1 THEN '수동완료'
         WHEN 2 THEN '조건부완료'
         END                                    AS 완료추적방식,
    FROM_UNIXTIME(cm.added)                     AS 추가일시
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id
WHERE c.id > 1
ORDER BY c.id, cs.section, FIND_IN_SET(cm.id, cs.sequence);

-- 3-2. 코스별 주차/모듈 수 요약
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    COUNT(DISTINCT cs.id)                       AS 총섹션수,
    COUNT(DISTINCT cm.id)                       AS 총활동수,
    GROUP_CONCAT(DISTINCT m.name ORDER BY m.name) AS 사용모듈종류
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id
WHERE c.id > 1
GROUP BY c.id, c.shortname
ORDER BY c.id;


-- 3-3. 특정 과목 주차별 활동 타입별 개수 분포
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    COALESCE(cs.name, CONCAT(cs.section, '주차')) AS 주차명,
    m.name                                      AS 모듈타입,
    COUNT(cm.id)                                AS 활동수,
    SUM(cm.visible)                             AS 표시중활동수,
    SUM(CASE WHEN cm.completion > 0 THEN 1 ELSE 0 END) AS 완료추적대상수
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id
WHERE c.id = @course_id
GROUP BY c.id, c.shortname, cs.section, cs.name, m.name
ORDER BY cs.section, m.name;


-- 3-4. 코스 전체 섹션(주차) 목록만 조회
-- 활동 없이 주차 정보만 필요할 때
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    COALESCE(cs.name, CONCAT(cs.section, '주차')) AS 주차명,
    cs.visible                                  AS 표시여부,
    LEFT(cs.summary, 300)                       AS 주차설명,
    LENGTH(cs.sequence)                         AS 활동순서길이,
    (SELECT COUNT(*)
     FROM mdl_course_modules cm2
     WHERE cm2.section = cs.id)                  AS 활동수,
    FROM_UNIXTIME(cs.timemodified)              AS 수정일시
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
WHERE c.id = @course_id
ORDER BY cs.section;


-- 3-5. 코스별 숨겨진(Stealth) 활동 조회
-- visible=0 이지만 course page 에는 보이는 활동
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    cm.id                                       AS cmid,
    m.name                                      AS 모듈타입,
    CASE m.name
        WHEN 'assign'   THEN (SELECT name FROM mdl_assign    WHERE id = cm.instance)
        WHEN 'quiz'     THEN (SELECT name FROM mdl_quiz      WHERE id = cm.instance)
        WHEN 'forum'    THEN (SELECT name FROM mdl_forum     WHERE id = cm.instance)
        ELSE CONCAT('[', m.name, ']')
    END                                         AS 활동명,
    cm.visible                                  AS 활동표시여부,
    cm.visibleoncoursepage                       AS 코스페이지표시여부,
    cm.completion                               AS 완료추적방식
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id
WHERE c.id = @course_id
  AND cm.visible = 0
ORDER BY cs.section, cm.id;


-- 3-6. 섹션별 활동 순서 검증
-- cs.sequence에 등록된 cm.id가 실제 존재하는지 확인
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    cs.name                                     AS 주차명,
    cm.id                                       AS cmid,
    m.name                                      AS 모듈타입,
    CASE WHEN FIND_IN_SET(cm.id, cs.sequence) > 0
         THEN '순서있음'
         ELSE '순서누락' END                    AS 순서등록여부,
    cm.instance                                 AS instance_id
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id
WHERE c.id = @course_id
  AND cs.section > 0  -- 0번은 일반 섹션 제외
ORDER BY cs.section, FIND_IN_SET(cm.id, cs.sequence);


-- 3-7. 특정 과목 전체 활동 타입별 빈도统计
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    m.name                                      AS 모듈타입,
    COUNT(cm.id)                                AS 개수,
    ROUND(COUNT(cm.id) * 100.0 / NULLIF(
        (SELECT COUNT(*) FROM mdl_course_modules cm2 WHERE cm2.course = c.id), 0), 1) AS 비율_퍼센트
FROM mdl_course c
JOIN mdl_course_modules cm  ON cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id
WHERE c.id = @course_id
GROUP BY c.id, c.shortname, m.name
ORDER BY COUNT(cm.id) DESC;


-- ============================================================
-- 4. 실제 모듈별 등록(콘텐츠) 정보
-- ============================================================

-- 4-1. 과제(assign) 상세
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    cm.id                                       AS cmid,
    a.id                                        AS assign_id,
    a.name                                      AS 과제명,
    a.grade                                     AS 배점,
    CASE WHEN a.duedate > 0
         THEN FROM_UNIXTIME(a.duedate)
         ELSE NULL END                          AS 마감일,
    CASE WHEN a.allowsubmissionsfromdate > 0
         THEN FROM_UNIXTIME(a.allowsubmissionsfromdate)
         ELSE NULL END                          AS 제출시작일,
    CASE WHEN a.cutoffdate > 0
         THEN FROM_UNIXTIME(a.cutoffdate)
         ELSE NULL END                          AS 최종마감일,
    a.nosubmissions                             AS 제출없음여부,
    a.teamsubmission                            AS 그룹제출여부,
    a.maxattempts                               AS 최대시도횟수,
    a.completionsubmit                          AS 제출시완료처리
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id AND m.name = 'assign'
JOIN mdl_assign a           ON cm.instance = a.id
ORDER BY c.id, cs.section, cm.id;

-- 4-2. 퀴즈(quiz) 상세
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    cm.id                                       AS cmid,
    q.id                                        AS quiz_id,
    q.name                                      AS 퀴즈명,
    q.grade                                     AS 최대점수,
    q.sumgrades                                 AS 문제점수합계,
    q.attempts                                  AS 최대시도횟수,
    q.timelimit                                 AS 시간제한_초,
    CASE WHEN q.timeopen > 0
         THEN FROM_UNIXTIME(q.timeopen)
         ELSE NULL END                          AS 응시시작일,
    CASE WHEN q.timeclose > 0
         THEN FROM_UNIXTIME(q.timeclose)
         ELSE NULL END                          AS 응시종료일,
    q.grademethod                               AS 성적산출방법,
    q.preferredbehaviour                        AS 문제행동방식,
    (SELECT COUNT(*) FROM mdl_quiz_slots qs
     WHERE qs.quizid = q.id)                    AS 문제수
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id AND m.name = 'quiz'
JOIN mdl_quiz q             ON cm.instance = q.id
ORDER BY c.id, cs.section, cm.id;

-- 4-3. 포럼(forum) 상세
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    cm.id                                       AS cmid,
    f.id                                        AS forum_id,
    f.name                                      AS 포럼명,
    f.type                                      AS 포럼타입,
    (SELECT COUNT(*) FROM mdl_forum_discussions fd
     WHERE fd.forum = f.id)                     AS 토론수,
    (SELECT COUNT(*) FROM mdl_forum_posts fp
     JOIN mdl_forum_discussions fd2 ON fp.discussion = fd2.id
     WHERE fd2.forum = f.id)                    AS 게시글수
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id AND m.name = 'forum'
JOIN mdl_forum f            ON cm.instance = f.id
ORDER BY c.id, cs.section, cm.id;

-- 4-4. 전체 모듈 통합 조회 (모듈 타입별 이름 가져오기)
-- ※ DB에 존재하는 모듈 테이블에 맞게 UNION 추가/제거하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    cm.id                                       AS cmid,
    m.name                                      AS 모듈타입,
    cm.instance                                 AS instance_id,
    CASE m.name
        WHEN 'assign'   THEN (SELECT name FROM mdl_assign    WHERE id = cm.instance)
        WHEN 'quiz'     THEN (SELECT name FROM mdl_quiz      WHERE id = cm.instance)
        WHEN 'forum'    THEN (SELECT name FROM mdl_forum     WHERE id = cm.instance)
        WHEN 'resource' THEN (SELECT name FROM mdl_resource  WHERE id = cm.instance)
        WHEN 'url'      THEN (SELECT name FROM mdl_url       WHERE id = cm.instance)
        WHEN 'page'     THEN (SELECT name FROM mdl_page      WHERE id = cm.instance)
        WHEN 'label'    THEN (SELECT name FROM mdl_label     WHERE id = cm.instance)
        WHEN 'book'     THEN (SELECT name FROM mdl_book      WHERE id = cm.instance)
        WHEN 'folder'   THEN (SELECT name FROM mdl_folder    WHERE id = cm.instance)
        WHEN 'chat'     THEN (SELECT name FROM mdl_chat      WHERE id = cm.instance)
        WHEN 'choice'   THEN (SELECT name FROM mdl_choice    WHERE id = cm.instance)
        WHEN 'feedback' THEN (SELECT name FROM mdl_feedback  WHERE id = cm.instance)
        WHEN 'glossary' THEN (SELECT name FROM mdl_glossary  WHERE id = cm.instance)
        WHEN 'lesson'   THEN (SELECT name FROM mdl_lesson    WHERE id = cm.instance)
        WHEN 'lti'      THEN (SELECT name FROM mdl_lti       WHERE id = cm.instance)
        WHEN 'scorm'    THEN (SELECT name FROM mdl_scorm     WHERE id = cm.instance)
        WHEN 'wiki'     THEN (SELECT name FROM mdl_wiki      WHERE id = cm.instance)
        WHEN 'workshop' THEN (SELECT name FROM mdl_workshop  WHERE id = cm.instance)
        WHEN 'h5pactivity' THEN (SELECT name FROM mdl_h5pactivity WHERE id = cm.instance)
        WHEN 'bigbluebuttonbn' THEN (SELECT name FROM mdl_bigbluebuttonbn WHERE id = cm.instance)
        ELSE CONCAT('[', m.name, '] instance:', cm.instance)
    END                                         AS 활동명,
    cm.visible                                  AS 표시여부,
    FROM_UNIXTIME(cm.added)                     AS 추가일시
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id
WHERE c.id > 1
ORDER BY c.id, cs.section, FIND_IN_SET(cm.id, cs.sequence);


-- 4-5. 특정 과목的活动(회차) 목록 + 가시성 + 완료 설정만 조회
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    cm.id                                       AS cmid,
    cs.section                                  AS 주차번호,
    COALESCE(cs.name, CONCAT(cs.section, '주차')) AS 주차명,
    m.name                                      AS 모듈타입,
    CASE m.name
        WHEN 'assign'   THEN (SELECT name FROM mdl_assign    WHERE id = cm.instance)
        WHEN 'quiz'     THEN (SELECT name FROM mdl_quiz      WHERE id = cm.instance)
        WHEN 'forum'    THEN (SELECT name FROM mdl_forum     WHERE id = cm.instance)
        WHEN 'resource' THEN (SELECT name FROM mdl_resource  WHERE id = cm.instance)
        WHEN 'url'      THEN (SELECT name FROM mdl_url       WHERE id = cm.instance)
        WHEN 'page'     THEN (SELECT name FROM mdl_page      WHERE id = cm.instance)
        WHEN 'label'    THEN (SELECT name FROM mdl_label     WHERE id = cm.instance)
        WHEN 'scorm'    THEN (SELECT name FROM mdl_scorm     WHERE id = cm.instance)
        WHEN 'h5pactivity' THEN (SELECT name FROM mdl_h5pactivity WHERE id = cm.instance)
        WHEN 'attendance' THEN (SELECT name FROM mdl_attendance WHERE id = cm.instance)
        ELSE CONCAT('[', m.name, ']')
    END                                         AS 활동명,
    cm.visible                                  AS 표시여부,
    cm.visibleoncoursepage                       AS 코스페이지표시,
    CASE cm.completion
         WHEN 0 THEN '추적안함'
         WHEN 1 THEN '수동완료'
         WHEN 2 THEN '조건부완료'
         END                                    AS 완료추적,
    cm.indent                                   AS 들여쓰기,
    cm.idnumber                                 AS 외부ID,
    FROM_UNIXTIME(cm.added)                     AS 추가일시
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id
WHERE c.id = @course_id
ORDER BY cs.section, FIND_IN_SET(cm.id, cs.sequence);


-- 4-6. 퀴즈(quiz) 상세 + 난이도/시간제한 정보
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    cm.id                                       AS cmid,
    q.id                                        AS quiz_id,
    q.name                                      AS 퀴즈명,
    q.grade                                     AS 최대점수,
    q.sumgrades                                 AS 문제점수합계,
    q.timelimit                                 AS 시간제한_초,
    CASE WHEN q.timelimit > 0
         THEN ROUND(q.timelimit / 60, 1)
         ELSE NULL END                          AS 시간제한_분,
    q.attempts                                  AS 최대시도횟수,
    CASE WHEN q.timeopen > 0
         THEN FROM_UNIXTIME(q.timeopen)
         ELSE NULL END                          AS 응시시작,
    CASE WHEN q.timeclose > 0
         THEN FROM_UNIXTIME(q.timeclose)
         ELSE NULL END                          AS 응시종료,
    q.preferredbehaviour                        AS 문제행동방식,
    q.shuffleanswers                            AS 답섞기,
    q.grademethod                               AS 성적산출방법,
    (SELECT COUNT(*) FROM mdl_quiz_slots qs WHERE qs.quizid = q.id) AS 문제수,
    cm.visible                                  AS 표시여부,
    CASE cm.completion
         WHEN 0 THEN '추적안함'
         WHEN 1 THEN '수동완료'
         WHEN 2 THEN '조건부완료'
         END                                    AS 완료추적방식
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id AND m.name = 'quiz'
JOIN mdl_quiz q             ON cm.instance = q.id
WHERE c.id = @course_id
ORDER BY cs.section, cm.id;


-- 4-7. 전체 코스 활동 模块(Module)分布统计
-- 전체 Moodle에서 가장 많이 사용되는活动模块統計
SELECT
    m.name                                      AS 모듈타입,
    COUNT(DISTINCT c.id)                        AS 사용코스수,
    COUNT(cm.id)                                AS 총활동수,
    ROUND(COUNT(cm.id) * 100.0 / NULLIF(
        (SELECT COUNT(*) FROM mdl_course_modules), 0), 1) AS 전체비율_퍼센트
FROM mdl_course c
JOIN mdl_course_modules cm  ON cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id
WHERE c.id > 1
GROUP BY m.name
HAVING COUNT(cm.id) > 0
ORDER BY COUNT(cm.id) DESC;


-- 4-8. 특정 과목 출석(attendance) 모듈 상세
-- ※ attendance 모듈이 없으면 결과 없음
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    cm.id                                       AS cmid,
    att.id                                      AS attendance_id,
    att.name                                    AS 출석활동명,
    att.intro                                   AS 출석설명,
    (SELECT COUNT(*)
     FROM mdl_attendance_sessions sess
     WHERE sess.attendanceid = att.id)         AS 총세션수,
    (SELECT COUNT(DISTINCT al.studentid)
     FROM mdl_attendance_log al
     JOIN mdl_attendance_sessions sess ON al.sessionid = sess.id
     WHERE sess.attendanceid = att.id)         AS 참여학생수,
    att.grade                                   AS 배점,
    cm.visible                                  AS 표시여부,
    CASE cm.completion
         WHEN 0 THEN '추적안함'
         WHEN 1 THEN '수동완료'
         WHEN 2 THEN '조건부완료'
         END                                    AS 완료추적방식
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id AND m.name = 'attendance'
JOIN mdl_attendance att     ON cm.instance = att.id
WHERE c.id = @course_id
ORDER BY cs.section, cm.id;


-- 4-9. 특정 과목 페이지(page) 모듈 상세
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    cm.id                                       AS cmid,
    p.id                                        AS page_id,
    p.name                                      AS 페이지명,
    LEFT(p.content, 500)                        AS 페이지내용_미리보기,
    p.contentformat                             AS 내용포맷,
    CASE p.display                               -- display: 0=inline, 1=new window, 2=pop-up, etc.
         WHEN 0 THEN '인라인'
         WHEN 1 THEN '새창'
         WHEN 2 THEN '팝업'
         ELSE CONCAT('type:', p.display)
    END                                         AS 표시방식,
    cm.visible                                  AS 표시여부,
    cm.completion                               AS 완료추적방식,
    FROM_UNIXTIME(cm.added)                     AS 추가일시,
    FROM_UNIXTIME(p.timemodified)              AS 수정일시
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id AND m.name = 'page'
JOIN mdl_page p             ON cm.instance = p.id
WHERE c.id = @course_id
ORDER BY cs.section, cm.id;


-- 4-10. 특정 과목 외부 URL 모듈 상세
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    cm.id                                       AS cmid,
    u.id                                        AS url_id,
    u.name                                      AS URL명,
    u.externalurl                               AS 외부URL,
    LEFT(u.intro, 200)                          AS 설명_미리보기,
    u.display                                   AS 표시방식,
    cm.visible                                  AS 표시여부,
    cm.completion                               AS 완료추적방식,
    FROM_UNIXTIME(cm.added)                     AS 추가일시
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id AND m.name = 'url'
JOIN mdl_url u              ON cm.instance = u.id
WHERE c.id = @course_id
ORDER BY cs.section, cm.id;


-- ============================================================
-- 5. 학생 참여 정보
-- ============================================================

-- 5-1. 활동별 완료 상태 (전체)
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    cm.id                                       AS cmid,
    m.name                                      AS 모듈타입,
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    CASE cmc.completionstate
         WHEN 0 THEN '미완료'
         WHEN 1 THEN '완료'
         WHEN 2 THEN '합격완료'
         WHEN 3 THEN '불합격완료'
         END                                    AS 완료상태,
    FROM_UNIXTIME(cmc.timemodified)             AS 완료일시,
    CASE WHEN cmc.overrideby > 0 THEN '수동재정의' ELSE NULL END AS 재정의여부
FROM mdl_course_modules_completion cmc
JOIN mdl_course_modules cm  ON cmc.coursemoduleid = cm.id
JOIN mdl_course_sections cs ON cm.section = cs.id
JOIN mdl_course c           ON cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id
JOIN mdl_user u             ON cmc.userid = u.id
WHERE u.deleted = 0
ORDER BY c.id, cs.section, cm.id, u.lastname;

-- 5-2. 코스 전체 완료 현황
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    FROM_UNIXTIME(cc.timeenrolled)              AS 등록시간,
    CASE WHEN cc.timestarted > 0
         THEN FROM_UNIXTIME(cc.timestarted)
         ELSE NULL END                          AS 학습시작시간,
    CASE WHEN cc.timecompleted IS NOT NULL
         THEN FROM_UNIXTIME(cc.timecompleted)
         ELSE NULL END                          AS 완료시간,
    CASE WHEN cc.timecompleted IS NOT NULL
         THEN '완료' ELSE '미완료' END           AS 완료여부
FROM mdl_course_completions cc
JOIN mdl_course c   ON cc.course = c.id
JOIN mdl_user u     ON cc.userid = u.id
WHERE u.deleted = 0
ORDER BY c.id, u.lastname;

-- 5-3. 과제 제출 현황
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    a.name                                      AS 과제명,
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    sub.status                                  AS 제출상태,
    sub.attemptnumber                           AS 시도번호,
    FROM_UNIXTIME(sub.timecreated)              AS 최초제출일,
    FROM_UNIXTIME(sub.timemodified)             AS 최종수정일,
    sub.latest                                  AS 최신여부,
    ag.grade                                    AS 점수,
    CASE WHEN ag.grade >= 0 THEN '채점완료'
         ELSE '미채점' END                       AS 채점상태,
    CASE WHEN a.duedate > 0 AND sub.timemodified > a.duedate
         THEN '지각' ELSE '정상' END             AS 지각여부
FROM mdl_assign_submission sub
JOIN mdl_assign a           ON sub.assignment = a.id
JOIN mdl_course c           ON a.course = c.id
JOIN mdl_course_modules cm  ON cm.instance = a.id AND cm.course = c.id
JOIN mdl_modules mo         ON cm.module = mo.id AND mo.name = 'assign'
JOIN mdl_course_sections cs ON cm.section = cs.id
JOIN mdl_user u             ON sub.userid = u.id
LEFT JOIN mdl_assign_grades ag ON ag.assignment = a.id
                                AND ag.userid = u.id
                                AND ag.attemptnumber = sub.attemptnumber
WHERE u.deleted = 0
  AND sub.latest = 1  -- 최신 제출만
ORDER BY c.id, cs.section, a.id, u.lastname;

-- 5-4. 퀴즈 시도 현황
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    q.name                                      AS 퀴즈명,
    q.grade                                     AS 퀴즈만점,
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    qa.attempt                                  AS 시도번호,
    qa.state                                    AS 상태,
    qa.sumgrades                                AS 획득점수,
    ROUND(qa.sumgrades / q.sumgrades * q.grade, 2) AS 환산점수,
    FROM_UNIXTIME(qa.timestart)                 AS 시작시간,
    CASE WHEN qa.timefinish > 0
         THEN FROM_UNIXTIME(qa.timefinish)
         ELSE NULL END                          AS 종료시간,
    CASE WHEN qa.timefinish > 0
         THEN ROUND((qa.timefinish - qa.timestart) / 60, 1)
         ELSE NULL END                          AS 소요시간_분
FROM mdl_quiz_attempts qa
JOIN mdl_quiz q             ON qa.quiz = q.id
JOIN mdl_course c           ON q.course = c.id
JOIN mdl_course_modules cm  ON cm.instance = q.id AND cm.course = c.id
JOIN mdl_modules mo         ON cm.module = mo.id AND mo.name = 'quiz'
JOIN mdl_course_sections cs ON cm.section = cs.id
JOIN mdl_user u             ON qa.userid = u.id
WHERE u.deleted = 0
  AND qa.preview = 0  -- 교수 미리보기 제외
ORDER BY c.id, cs.section, q.id, u.lastname, qa.attempt;

-- 5-5. 포럼 참여 현황
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    f.name                                      AS 포럼명,
    fd.name                                     AS 토론주제,
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    fp.subject                                  AS 게시글제목,
    LEFT(fp.message, 200)                       AS 게시글내용_미리보기,
    FROM_UNIXTIME(fp.created)                   AS 작성일시,
    CASE WHEN fp.parent = 0 THEN '원글' ELSE '답글' END AS 글유형
FROM mdl_forum_posts fp
JOIN mdl_forum_discussions fd ON fp.discussion = fd.id
JOIN mdl_forum f              ON fd.forum = f.id
JOIN mdl_course c             ON f.course = c.id
JOIN mdl_course_modules cm    ON cm.instance = f.id AND cm.course = c.id
JOIN mdl_modules mo           ON cm.module = mo.id AND mo.name = 'forum'
JOIN mdl_course_sections cs   ON cm.section = cs.id
JOIN mdl_user u               ON fp.userid = u.id
WHERE u.deleted = 0
ORDER BY c.id, cs.section, f.id, fd.id, fp.created;

-- 5-6. 특정 과목 과제 출제 정보 조회
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    c.fullname                                  AS 코스명,
    cs.section                                  AS 주차번호,
    COALESCE(cs.name,
             CONCAT(cs.section, '주차'))        AS 주차명,
    cm.id                                       AS cmid,
    a.id                                        AS assign_id,
    a.name                                      AS 과제명,
    a.intro                                     AS 과제설명,
    a.grade                                     AS 배점,
    CASE WHEN a.allowsubmissionsfromdate > 0
         THEN FROM_UNIXTIME(a.allowsubmissionsfromdate)
         ELSE NULL END                          AS 제출시작일,
    CASE WHEN a.duedate > 0
         THEN FROM_UNIXTIME(a.duedate)
         ELSE NULL END                          AS 마감일,
    CASE WHEN a.cutoffdate > 0
         THEN FROM_UNIXTIME(a.cutoffdate)
         ELSE NULL END                          AS 최종마감일,
    a.nosubmissions                             AS 오프라인과제여부,
    a.submissiondrafts                          AS 초안제출사용,
    a.teamsubmission                            AS 그룹제출여부,
    a.maxattempts                               AS 최대시도횟수,
    a.completionsubmit                          AS 제출시완료처리,
    -- 과제 출제 시 교수가 첨부한 파일 (intro 영역)
    (SELECT GROUP_CONCAT(
                CONCAT(f.filename, ' (', ROUND(f.filesize/1024, 1), 'KB)')
                SEPARATOR ', '
            )
     FROM mdl_files f
     JOIN mdl_context ctx ON f.contextid = ctx.id
     WHERE ctx.contextlevel = 70  -- 모듈 컨텍스트
       AND ctx.instanceid = cm.id
       AND f.component = 'mod_assign'
       AND f.filearea = 'introattachment'
       AND f.filename <> '.')                   AS 출제첨부파일,
    (SELECT COUNT(DISTINCT sub.userid)
     FROM mdl_assign_submission sub
     WHERE sub.assignment = a.id
       AND sub.status = 'submitted'
       AND sub.latest = 1)                      AS 제출완료_학생수,
    (SELECT COUNT(DISTINCT ag.userid)
     FROM mdl_assign_grades ag
     WHERE ag.assignment = a.id
       AND ag.grade >= 0)                       AS 채점완료_학생수,
    FROM_UNIXTIME(a.timemodified)               AS 과제수정일시
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id AND m.name = 'assign'
JOIN mdl_assign a           ON cm.instance = a.id
WHERE c.id = @course_id
ORDER BY cs.section, cm.id;


-- 5-7. 특정 과목 학생 과제 제출 정보 (첨부파일 포함)
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    a.id                                        AS assign_id,
    a.name                                      AS 과제명,
    a.grade                                     AS 배점,
    CASE WHEN a.duedate > 0
         THEN FROM_UNIXTIME(a.duedate)
         ELSE NULL END                          AS 마감일,
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    u.email                                     AS 이메일,
    sub.id                                      AS submission_id,
    sub.status                                  AS 제출상태,
    sub.attemptnumber                           AS 시도번호,
    FROM_UNIXTIME(sub.timecreated)              AS 최초제출일,
    FROM_UNIXTIME(sub.timemodified)             AS 최종수정일,
    sub.latest                                  AS 최신여부,
    -- 온라인 텍스트 제출 내용
    (SELECT LEFT(aot.onlinetext, 500)
     FROM mdl_assignsubmission_onlinetext aot
     WHERE aot.submission = sub.id
       AND aot.assignment = a.id)               AS 온라인텍스트_미리보기,
    -- 제출 첨부파일 목록
    (SELECT GROUP_CONCAT(
                CONCAT(f.filename, ' (', ROUND(f.filesize/1024, 1), 'KB)')
                ORDER BY f.filename
                SEPARATOR ', '
            )
     FROM mdl_files f
     JOIN mdl_context ctx ON f.contextid = ctx.id
     WHERE ctx.contextlevel = 70
       AND ctx.instanceid = cm.id
       AND f.component = 'assignsubmission_file'
       AND f.filearea = 'submission_files'
       AND f.itemid = sub.id
       AND f.filename <> '.')                   AS 제출파일목록,
    -- 제출 파일 수
    (SELECT COUNT(*)
     FROM mdl_files f
     JOIN mdl_context ctx ON f.contextid = ctx.id
     WHERE ctx.contextlevel = 70
       AND ctx.instanceid = cm.id
       AND f.component = 'assignsubmission_file'
       AND f.filearea = 'submission_files'
       AND f.itemid = sub.id
       AND f.filename <> '.')                   AS 제출파일수,
    -- 채점 정보
    ag.grade                                    AS 점수,
    CASE WHEN ag.grade IS NOT NULL AND ag.grade >= 0
         THEN '채점완료' ELSE '미채점' END       AS 채점상태,
    CASE WHEN ag.grade IS NOT NULL
         THEN FROM_UNIXTIME(ag.timemodified)
         ELSE NULL END                          AS 채점일시,
    -- 피드백 코멘트
    (SELECT LEFT(afc.commenttext, 500)
     FROM mdl_assignfeedback_comments afc
     WHERE afc.assignment = a.id
       AND afc.grade = ag.id)                   AS 피드백코멘트,
    -- 피드백 파일 (교수가 학생에게 돌려준 파일)
    (SELECT GROUP_CONCAT(
                CONCAT(f.filename, ' (', ROUND(f.filesize/1024, 1), 'KB)')
                ORDER BY f.filename
                SEPARATOR ', '
            )
     FROM mdl_files f
     JOIN mdl_context ctx ON f.contextid = ctx.id
     WHERE ctx.contextlevel = 70
       AND ctx.instanceid = cm.id
       AND f.component = 'assignfeedback_file'
       AND f.filearea = 'feedback_files'
       AND f.itemid = ag.id
       AND f.filename <> '.')                   AS 피드백파일목록,
    -- 지각 여부
    CASE WHEN a.duedate > 0 AND sub.timemodified > a.duedate
         THEN '지각' ELSE '정상' END             AS 지각여부,
    CASE WHEN a.duedate > 0 AND sub.timemodified > a.duedate
         THEN ROUND((sub.timemodified - a.duedate) / 3600, 1)
         ELSE NULL END                          AS 지각시간_시간
FROM mdl_assign_submission sub
JOIN mdl_assign a           ON sub.assignment = a.id
JOIN mdl_course c           ON a.course = c.id
JOIN mdl_course_modules cm  ON cm.instance = a.id AND cm.course = c.id
JOIN mdl_modules mo         ON cm.module = mo.id AND mo.name = 'assign'
JOIN mdl_course_sections cs ON cm.section = cs.id
JOIN mdl_user u             ON sub.userid = u.id
LEFT JOIN mdl_assign_grades ag ON ag.assignment = a.id
                                AND ag.userid = u.id
                                AND ag.attemptnumber = sub.attemptnumber
WHERE u.deleted = 0
  AND sub.latest = 1
  AND sub.status = 'submitted'
  AND c.id = @course_id
ORDER BY cs.section, a.id, u.lastname, u.firstname;


-- 5-8. 특정 과목 제출 첨부파일 상세 목록 (파일별 1행)
-- ※ 파일 경로 복원이 필요할 때 사용
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    a.name                                      AS 과제명,
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    CONCAT(u.lastname, u.firstname)             AS 학생명,
    sub.id                                      AS submission_id,
    f.id                                        AS file_id,
    f.contenthash                               AS 컨텐츠해시,
    f.filename                                  AS 파일명,
    f.filepath                                  AS 파일경로,
    f.mimetype                                  AS MIME타입,
    ROUND(f.filesize / 1024, 1)                 AS 파일크기_KB,
    f.author                                    AS 작성자,
    FROM_UNIXTIME(f.timecreated)                AS 파일생성일시,
    FROM_UNIXTIME(f.timemodified)               AS 파일수정일시,
    -- 실제 파일 저장 경로 (moodledata 디렉토리 내)
    CONCAT(
        LEFT(f.contenthash, 2), '/',
        SUBSTRING(f.contenthash, 3, 2), '/',
        f.contenthash
    )                                           AS 실제저장경로
FROM mdl_files f
JOIN mdl_context ctx        ON f.contextid = ctx.id
JOIN mdl_course_modules cm  ON ctx.instanceid = cm.id AND ctx.contextlevel = 70
JOIN mdl_modules mo         ON cm.module = mo.id AND mo.name = 'assign'
JOIN mdl_assign a           ON cm.instance = a.id
JOIN mdl_course c           ON a.course = c.id
JOIN mdl_assign_submission sub ON f.itemid = sub.id
                                AND sub.assignment = a.id
JOIN mdl_user u             ON sub.userid = u.id
WHERE f.component = 'assignsubmission_file'
  AND f.filearea = 'submission_files'
  AND f.filename <> '.'
  AND u.deleted = 0
  AND sub.latest = 1
  AND c.id = @course_id
ORDER BY a.name, u.lastname, u.firstname, f.filename;


-- ============================================================
-- 6. 주회차별 콘텐츠 정보 + 학생 학습/출석 정보
-- ============================================================

-- 6-1. 특정 과목 주회차별 등록 콘텐츠 상세 정보
-- 각 주차(섹션)에 어떤 활동/자원이 등록되어 있는지 + 콘텐츠 상세
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    c.fullname                                  AS 코스명,
    cs.section                                  AS 주차번호,
    COALESCE(cs.name,
             CONCAT(cs.section, '주차'))        AS 주차명,
    cs.visible                                  AS 주차표시여부,
    LEFT(cs.summary, 200)                       AS 주차설명,
    cm.id                                       AS cmid,
    m.name                                      AS 모듈타입,
    cm.instance                                 AS instance_id,
    -- 활동/자원명 (모듈타입별 동적 조회)
    CASE m.name
        WHEN 'assign'     THEN (SELECT name FROM mdl_assign     WHERE id = cm.instance)
        WHEN 'quiz'       THEN (SELECT name FROM mdl_quiz       WHERE id = cm.instance)
        WHEN 'forum'      THEN (SELECT name FROM mdl_forum      WHERE id = cm.instance)
        WHEN 'resource'   THEN (SELECT name FROM mdl_resource   WHERE id = cm.instance)
        WHEN 'url'        THEN (SELECT name FROM mdl_url        WHERE id = cm.instance)
        WHEN 'page'       THEN (SELECT name FROM mdl_page       WHERE id = cm.instance)
        WHEN 'label'      THEN (SELECT name FROM mdl_label      WHERE id = cm.instance)
        WHEN 'book'       THEN (SELECT name FROM mdl_book       WHERE id = cm.instance)
        WHEN 'folder'     THEN (SELECT name FROM mdl_folder     WHERE id = cm.instance)
        WHEN 'chat'       THEN (SELECT name FROM mdl_chat       WHERE id = cm.instance)
        WHEN 'choice'     THEN (SELECT name FROM mdl_choice     WHERE id = cm.instance)
        WHEN 'feedback'   THEN (SELECT name FROM mdl_feedback   WHERE id = cm.instance)
        WHEN 'glossary'   THEN (SELECT name FROM mdl_glossary   WHERE id = cm.instance)
        WHEN 'lesson'     THEN (SELECT name FROM mdl_lesson     WHERE id = cm.instance)
        WHEN 'lti'        THEN (SELECT name FROM mdl_lti        WHERE id = cm.instance)
        WHEN 'scorm'      THEN (SELECT name FROM mdl_scorm      WHERE id = cm.instance)
        WHEN 'wiki'       THEN (SELECT name FROM mdl_wiki       WHERE id = cm.instance)
        WHEN 'workshop'   THEN (SELECT name FROM mdl_workshop   WHERE id = cm.instance)
        WHEN 'h5pactivity' THEN (SELECT name FROM mdl_h5pactivity WHERE id = cm.instance)
        WHEN 'attendance' THEN (SELECT name FROM mdl_attendance WHERE id = cm.instance)
        WHEN 'bigbluebuttonbn' THEN (SELECT name FROM mdl_bigbluebuttonbn WHERE id = cm.instance)
        ELSE CONCAT('[', m.name, '] instance:', cm.instance)
    END                                         AS 콘텐츠명,
    -- 활동/자원 설명 (주요 모듈의 intro 필드)
    CASE m.name
        WHEN 'assign'     THEN (SELECT LEFT(intro, 300) FROM mdl_assign     WHERE id = cm.instance)
        WHEN 'quiz'       THEN (SELECT LEFT(intro, 300) FROM mdl_quiz       WHERE id = cm.instance)
        WHEN 'forum'      THEN (SELECT LEFT(intro, 300) FROM mdl_forum      WHERE id = cm.instance)
        WHEN 'resource'   THEN (SELECT LEFT(intro, 300) FROM mdl_resource   WHERE id = cm.instance)
        WHEN 'page'       THEN (SELECT LEFT(intro, 300) FROM mdl_page       WHERE id = cm.instance)
        WHEN 'book'       THEN (SELECT LEFT(intro, 300) FROM mdl_book       WHERE id = cm.instance)
        WHEN 'scorm'      THEN (SELECT LEFT(intro, 300) FROM mdl_scorm      WHERE id = cm.instance)
        WHEN 'lesson'     THEN (SELECT LEFT(intro, 300) FROM mdl_lesson     WHERE id = cm.instance)
        WHEN 'h5pactivity' THEN (SELECT LEFT(intro, 300) FROM mdl_h5pactivity WHERE id = cm.instance)
        WHEN 'attendance' THEN (SELECT LEFT(intro, 300) FROM mdl_attendance WHERE id = cm.instance)
        ELSE NULL
    END                                         AS 콘텐츠설명,
    cm.visible                                  AS 활동표시여부,
    cm.indent                                   AS 들여쓰기,
    CASE cm.completion
         WHEN 0 THEN '추적안함'
         WHEN 1 THEN '수동완료'
         WHEN 2 THEN '조건부완료'
         END                                    AS 완료추적방식,
    -- 첨부파일 (콘텐츠에 등록된 파일)
    (SELECT GROUP_CONCAT(
                CONCAT(f.filename, ' (', ROUND(f.filesize/1024, 1), 'KB)')
                ORDER BY f.sortorder, f.filename
                SEPARATOR ', '
            )
     FROM mdl_files f
     JOIN mdl_context ctx ON f.contextid = ctx.id
     WHERE ctx.contextlevel = 70
       AND ctx.instanceid = cm.id
       AND f.filename <> '.'
       AND f.filesize > 0
       AND f.filearea NOT IN ('draft'))         AS 등록파일목록,
    FROM_UNIXTIME(cm.added)                     AS 추가일시
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id
WHERE c.id = @course_id
ORDER BY cs.section, FIND_IN_SET(cm.id, cs.sequence);


-- 6-2. 특정 과목 학생별 콘텐츠 학습(완료) 현황
-- 주회차별 모든 활동에 대해 학생의 완료 상태를 조회
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    COALESCE(cs.name,
             CONCAT(cs.section, '주차'))        AS 주차명,
    cm.id                                       AS cmid,
    m.name                                      AS 모듈타입,
    CASE m.name
        WHEN 'assign'     THEN (SELECT name FROM mdl_assign     WHERE id = cm.instance)
        WHEN 'quiz'       THEN (SELECT name FROM mdl_quiz       WHERE id = cm.instance)
        WHEN 'forum'      THEN (SELECT name FROM mdl_forum      WHERE id = cm.instance)
        WHEN 'resource'   THEN (SELECT name FROM mdl_resource   WHERE id = cm.instance)
        WHEN 'url'        THEN (SELECT name FROM mdl_url        WHERE id = cm.instance)
        WHEN 'page'       THEN (SELECT name FROM mdl_page       WHERE id = cm.instance)
        WHEN 'scorm'      THEN (SELECT name FROM mdl_scorm      WHERE id = cm.instance)
        WHEN 'h5pactivity' THEN (SELECT name FROM mdl_h5pactivity WHERE id = cm.instance)
        WHEN 'attendance' THEN (SELECT name FROM mdl_attendance WHERE id = cm.instance)
        ELSE CONCAT('[', m.name, '] instance:', cm.instance)
    END                                         AS 콘텐츠명,
    CASE cm.completion
         WHEN 0 THEN '추적안함'
         WHEN 1 THEN '수동완료'
         WHEN 2 THEN '조건부완료'
         END                                    AS 완료추적방식,
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    -- 완료 상태
    CASE COALESCE(cmc.completionstate, 0)
         WHEN 0 THEN '미완료'
         WHEN 1 THEN '완료'
         WHEN 2 THEN '합격완료'
         WHEN 3 THEN '불합격완료'
         END                                    AS 완료상태,
    CASE WHEN cmc.timemodified IS NOT NULL
         THEN FROM_UNIXTIME(cmc.timemodified)
         ELSE NULL END                          AS 완료일시,
    CASE WHEN cmc.overrideby > 0
         THEN '수동재정의' ELSE NULL END         AS 재정의여부,
    -- 조회 수 (로그 기반)
    (SELECT COUNT(*)
     FROM mdl_logstore_standard_log l
     WHERE l.contextinstanceid = cm.id
       AND l.contextlevel = 70
       AND l.userid = u.id
       AND l.action = 'viewed')                 AS 조회수,
    -- 최근 접근 시간
    (SELECT FROM_UNIXTIME(MAX(l.timecreated))
     FROM mdl_logstore_standard_log l
     WHERE l.contextinstanceid = cm.id
       AND l.contextlevel = 70
       AND l.userid = u.id
       AND l.action = 'viewed')                 AS 최근접근일시
FROM mdl_user_enrolments ue
JOIN mdl_enrol e            ON ue.enrolid = e.id
JOIN mdl_course c           ON e.courseid = c.id
JOIN mdl_user u             ON ue.userid = u.id
JOIN mdl_role_assignments ra ON ra.userid = u.id
JOIN mdl_context ctx_ra     ON ra.contextid = ctx_ra.id
                            AND ctx_ra.contextlevel = 50
                            AND ctx_ra.instanceid = c.id
JOIN mdl_role r             ON ra.roleid = r.id AND r.shortname = 'student'
CROSS JOIN mdl_course_modules cm
JOIN mdl_course_sections cs ON cm.section = cs.id
JOIN mdl_modules m          ON cm.module = m.id
LEFT JOIN mdl_course_modules_completion cmc
    ON cmc.coursemoduleid = cm.id AND cmc.userid = u.id
WHERE c.id = @course_id
  AND cm.course = c.id
  AND cm.visible = 1
  AND u.deleted = 0
  AND ue.status = 0
ORDER BY cs.section, FIND_IN_SET(cm.id, cs.sequence), u.lastname, u.firstname;


-- 6-3. 특정 과목 출석 모듈 세부 조회
-- attendance 모듈이 설치된 경우 세션별 학생 출석 기록
-- ※ attendance 모듈이 없으면 결과 없음
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    att.name                                    AS 출석활동명,
    sess.id                                     AS session_id,
    sess.description                            AS 세션설명,
    FROM_UNIXTIME(sess.sessdate)                AS 세션일시,
    ROUND(sess.duration / 60)                   AS 세션시간_분,
    sess.groupid                                AS 그룹ID,
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    al.statusid                                 AS status_id,
    ast.acronym                                 AS 상태약어,
    ast.description                             AS 출석상태,
    ast.grade                                   AS 출석점수,
    CASE WHEN al.timetaken > 0
         THEN FROM_UNIXTIME(al.timetaken)
         ELSE NULL END                          AS 기록일시,
    al.remarks                                  AS 비고,
    CASE WHEN al.id IS NULL THEN '미기록'
         ELSE '기록완료' END                     AS 기록여부
FROM mdl_attendance att
JOIN mdl_course c           ON att.course = c.id
JOIN mdl_course_modules cm  ON cm.instance = att.id AND cm.course = c.id
JOIN mdl_modules mo         ON cm.module = mo.id AND mo.name = 'attendance'
JOIN mdl_course_sections cs ON cm.section = cs.id
JOIN mdl_attendance_sessions sess ON sess.attendanceid = att.id
-- 수강생 전원과 CROSS JOIN하여 미기록 학생도 표시
CROSS JOIN (
    SELECT DISTINCT u2.id, u2.username, u2.lastname, u2.firstname
    FROM mdl_user_enrolments ue2
    JOIN mdl_enrol e2        ON ue2.enrolid = e2.id
    JOIN mdl_user u2         ON ue2.userid = u2.id
    JOIN mdl_role_assignments ra2 ON ra2.userid = u2.id
    JOIN mdl_context ctx2    ON ra2.contextid = ctx2.id
                             AND ctx2.contextlevel = 50
                             AND ctx2.instanceid = e2.courseid
    JOIN mdl_role r2         ON ra2.roleid = r2.id AND r2.shortname = 'student'
    WHERE e2.courseid = @course_id
      AND u2.deleted = 0
      AND ue2.status = 0
) u
LEFT JOIN mdl_attendance_log al    ON al.sessionid = sess.id AND al.studentid = u.id
LEFT JOIN mdl_attendance_statuses ast ON al.statusid = ast.id
WHERE c.id = @course_id
ORDER BY sess.sessdate, u.lastname, u.firstname;


-- 6-4. 특정 과목 학생별 주차별 학습 진행률 요약
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    COALESCE(cs.name,
             CONCAT(cs.section, '주차'))        AS 주차명,
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    -- 해당 주차 전체 활동 수 (표시 + 완료추적 대상)
    COUNT(DISTINCT cm.id)                       AS 전체활동수,
    -- 완료추적 대상 활동 수
    COUNT(DISTINCT CASE WHEN cm.completion > 0
                        THEN cm.id END)         AS 추적대상수,
    -- 완료한 활동 수
    COUNT(DISTINCT CASE WHEN cmc.completionstate > 0
                        THEN cm.id END)         AS 완료수,
    -- 진행률 (%)
    CASE WHEN COUNT(DISTINCT CASE WHEN cm.completion > 0 THEN cm.id END) > 0
         THEN ROUND(
              COUNT(DISTINCT CASE WHEN cmc.completionstate > 0 THEN cm.id END)
              * 100.0
              / COUNT(DISTINCT CASE WHEN cm.completion > 0 THEN cm.id END), 1)
         ELSE NULL END                          AS 진행률_퍼센트,
    -- 출석 상태 요약 (attendance 모듈이 있는 경우)
    (SELECT GROUP_CONCAT(
                CONCAT(ast2.acronym, ':', cnt)
                ORDER BY ast2.id
                SEPARATOR ' / '
            )
     FROM (
         SELECT al2.statusid, COUNT(*) AS cnt
         FROM mdl_attendance att2
         JOIN mdl_course_modules cm2 ON cm2.instance = att2.id AND cm2.course = c.id
         JOIN mdl_modules mo2        ON cm2.module = mo2.id AND mo2.name = 'attendance'
         JOIN mdl_course_sections cs2 ON cm2.section = cs2.id AND cs2.section = cs.section
         JOIN mdl_attendance_sessions sess2 ON sess2.attendanceid = att2.id
         JOIN mdl_attendance_log al2 ON al2.sessionid = sess2.id AND al2.studentid = u.id
         WHERE att2.course = c.id
         GROUP BY al2.statusid
     ) sub_att
     JOIN mdl_attendance_statuses ast2 ON sub_att.statusid = ast2.id
    )                                           AS 출석요약
FROM mdl_user_enrolments ue
JOIN mdl_enrol e            ON ue.enrolid = e.id
JOIN mdl_course c           ON e.courseid = c.id
JOIN mdl_user u             ON ue.userid = u.id
JOIN mdl_role_assignments ra ON ra.userid = u.id
JOIN mdl_context ctx_ra     ON ra.contextid = ctx_ra.id
                            AND ctx_ra.contextlevel = 50
                            AND ctx_ra.instanceid = c.id
JOIN mdl_role r             ON ra.roleid = r.id AND r.shortname = 'student'
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id AND cm.visible = 1
LEFT JOIN mdl_course_modules_completion cmc
    ON cmc.coursemoduleid = cm.id AND cmc.userid = u.id
WHERE c.id = @course_id
  AND u.deleted = 0
  AND ue.status = 0
GROUP BY c.id, c.shortname, cs.section, cs.name, u.id, u.username, u.lastname, u.firstname
ORDER BY cs.section, u.lastname, u.firstname;


-- ============================================================
-- 7. 과제 및 동영상 학습 정보 조회
-- ============================================================

-- 7-1. 특정 과목 과제 출제 + 제출 + 채점 통합 조회
-- 과제별 출제 설정과 학생별 제출/채점 정보를 한 번에 조회
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    COALESCE(cs.name,
             CONCAT(cs.section, '주차'))        AS 주차명,
    cm.id                                       AS cmid,
    a.id                                        AS assign_id,
    a.name                                      AS 과제명,
    LEFT(a.intro, 300)                          AS 과제설명,
    a.grade                                     AS 배점,
    CASE WHEN a.allowsubmissionsfromdate > 0
         THEN FROM_UNIXTIME(a.allowsubmissionsfromdate)
         ELSE NULL END                          AS 제출시작일,
    CASE WHEN a.duedate > 0
         THEN FROM_UNIXTIME(a.duedate)
         ELSE NULL END                          AS 마감일,
    CASE WHEN a.cutoffdate > 0
         THEN FROM_UNIXTIME(a.cutoffdate)
         ELSE NULL END                          AS 최종마감일,
    a.nosubmissions                             AS 오프라인과제여부,
    a.teamsubmission                            AS 그룹제출여부,
    a.maxattempts                               AS 최대시도횟수,
    -- 출제 첨부파일
    (SELECT GROUP_CONCAT(
                CONCAT(f.filename, ' (', ROUND(f.filesize/1024,1), 'KB)')
                SEPARATOR ', ')
     FROM mdl_files f
     JOIN mdl_context ctx ON f.contextid = ctx.id
     WHERE ctx.contextlevel = 70 AND ctx.instanceid = cm.id
       AND f.component = 'mod_assign'
       AND f.filearea = 'introattachment'
       AND f.filename <> '.')                   AS 출제첨부파일,
    -- 학생 정보
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    -- 제출 정보
    sub.id                                      AS submission_id,
    COALESCE(sub.status, '미제출')              AS 제출상태,
    sub.attemptnumber                           AS 시도번호,
    CASE WHEN sub.timecreated > 0
         THEN FROM_UNIXTIME(sub.timecreated)
         ELSE NULL END                          AS 최초제출일,
    CASE WHEN sub.timemodified > 0
         THEN FROM_UNIXTIME(sub.timemodified)
         ELSE NULL END                          AS 최종수정일,
    -- 온라인 텍스트
    (SELECT LEFT(aot.onlinetext, 300)
     FROM mdl_assignsubmission_onlinetext aot
     WHERE aot.submission = sub.id
       AND aot.assignment = a.id)               AS 온라인텍스트_미리보기,
    -- 제출 파일
    (SELECT GROUP_CONCAT(
                CONCAT(f.filename, ' (', ROUND(f.filesize/1024,1), 'KB)')
                ORDER BY f.filename SEPARATOR ', ')
     FROM mdl_files f
     JOIN mdl_context ctx ON f.contextid = ctx.id
     WHERE ctx.contextlevel = 70 AND ctx.instanceid = cm.id
       AND f.component = 'assignsubmission_file'
       AND f.filearea = 'submission_files'
       AND f.itemid = sub.id
       AND f.filename <> '.')                   AS 제출파일목록,
    -- 채점
    ag.grade                                    AS 점수,
    CASE WHEN ag.grade IS NOT NULL AND ag.grade >= 0
         THEN '채점완료' ELSE '미채점' END       AS 채점상태,
    CASE WHEN ag.grade IS NOT NULL
         THEN FROM_UNIXTIME(ag.timemodified)
         ELSE NULL END                          AS 채점일시,
    -- 피드백
    (SELECT LEFT(afc.commenttext, 300)
     FROM mdl_assignfeedback_comments afc
     WHERE afc.assignment = a.id AND afc.grade = ag.id) AS 피드백코멘트,
    -- 지각
    CASE WHEN a.duedate > 0 AND sub.timemodified > a.duedate
         THEN '지각' ELSE '정상' END             AS 지각여부,
    -- 완료 추적
    CASE COALESCE(cmc.completionstate, 0)
         WHEN 0 THEN '미완료'
         WHEN 1 THEN '완료'
         WHEN 2 THEN '합격완료'
         WHEN 3 THEN '불합격완료'
         END                                    AS 활동완료상태
FROM mdl_assign a
JOIN mdl_course c           ON a.course = c.id
JOIN mdl_course_modules cm  ON cm.instance = a.id AND cm.course = c.id
JOIN mdl_modules mo         ON cm.module = mo.id AND mo.name = 'assign'
JOIN mdl_course_sections cs ON cm.section = cs.id
-- 수강생 전원 (미제출 학생도 표시)
CROSS JOIN (
    SELECT DISTINCT u2.id, u2.username, u2.lastname, u2.firstname
    FROM mdl_user_enrolments ue2
    JOIN mdl_enrol e2        ON ue2.enrolid = e2.id
    JOIN mdl_user u2         ON ue2.userid = u2.id
    JOIN mdl_role_assignments ra2 ON ra2.userid = u2.id
    JOIN mdl_context ctx2    ON ra2.contextid = ctx2.id
                             AND ctx2.contextlevel = 50
                             AND ctx2.instanceid = e2.courseid
    JOIN mdl_role r2         ON ra2.roleid = r2.id AND r2.shortname = 'student'
    WHERE e2.courseid = @course_id
      AND u2.deleted = 0 AND ue2.status = 0
) u
LEFT JOIN mdl_assign_submission sub
    ON sub.assignment = a.id AND sub.userid = u.id AND sub.latest = 1
LEFT JOIN mdl_assign_grades ag
    ON ag.assignment = a.id AND ag.userid = u.id AND ag.attemptnumber = sub.attemptnumber
LEFT JOIN mdl_course_modules_completion cmc
    ON cmc.coursemoduleid = cm.id AND cmc.userid = u.id
WHERE c.id = @course_id
ORDER BY cs.section, a.id, u.lastname, u.firstname;


-- 7-2. 특정 과목 동영상 콘텐츠 목록 조회
-- resource(파일), url, scorm, h5pactivity, lti 중 동영상 관련 콘텐츠
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    COALESCE(cs.name,
             CONCAT(cs.section, '주차'))        AS 주차명,
    cm.id                                       AS cmid,
    m.name                                      AS 모듈타입,
    -- 콘텐츠명
    CASE m.name
        WHEN 'resource' THEN (SELECT name FROM mdl_resource WHERE id = cm.instance)
        WHEN 'url'      THEN (SELECT name FROM mdl_url      WHERE id = cm.instance)
        WHEN 'scorm'    THEN (SELECT name FROM mdl_scorm    WHERE id = cm.instance)
        WHEN 'h5pactivity' THEN (SELECT name FROM mdl_h5pactivity WHERE id = cm.instance)
        WHEN 'lti'      THEN (SELECT name FROM mdl_lti      WHERE id = cm.instance)
        WHEN 'label'    THEN (SELECT name FROM mdl_label     WHERE id = cm.instance)
        WHEN 'page'     THEN (SELECT name FROM mdl_page      WHERE id = cm.instance)
        ELSE CONCAT('[', m.name, '] ', cm.instance)
    END                                         AS 콘텐츠명,
    -- 콘텐츠 설명
    CASE m.name
        WHEN 'resource' THEN (SELECT LEFT(intro, 300) FROM mdl_resource WHERE id = cm.instance)
        WHEN 'url'      THEN (SELECT LEFT(intro, 300) FROM mdl_url      WHERE id = cm.instance)
        WHEN 'scorm'    THEN (SELECT LEFT(intro, 300) FROM mdl_scorm    WHERE id = cm.instance)
        WHEN 'h5pactivity' THEN (SELECT LEFT(intro, 300) FROM mdl_h5pactivity WHERE id = cm.instance)
        WHEN 'lti'      THEN (SELECT LEFT(intro, 300) FROM mdl_lti      WHERE id = cm.instance)
        ELSE NULL
    END                                         AS 콘텐츠설명,
    -- URL (url 모듈인 경우)
    CASE m.name
        WHEN 'url' THEN (SELECT externalurl FROM mdl_url WHERE id = cm.instance)
        WHEN 'lti' THEN (SELECT toolurl FROM mdl_lti WHERE id = cm.instance)
        ELSE NULL
    END                                         AS 외부URL,
    -- 동영상 파일 정보 (resource/파일 업로드 방식)
    (SELECT GROUP_CONCAT(
                CONCAT(f.filename, ' [', f.mimetype, '] (',
                       ROUND(f.filesize/1024/1024, 2), 'MB)')
                ORDER BY f.sortorder SEPARATOR ', ')
     FROM mdl_files f
     JOIN mdl_context ctx ON f.contextid = ctx.id
     WHERE ctx.contextlevel = 70 AND ctx.instanceid = cm.id
       AND f.filename <> '.'
       AND f.filesize > 0
       AND f.filearea NOT IN ('draft'))         AS 등록파일,
    -- SCORM 패키지 정보
    CASE WHEN m.name = 'scorm' THEN
        (SELECT CONCAT('SCO수:', COUNT(*))
         FROM mdl_scorm_scoes ss
         WHERE ss.scorm = cm.instance
           AND ss.scormtype <> '')
        ELSE NULL END                           AS SCORM정보,
    cm.visible                                  AS 표시여부,
    CASE cm.completion
         WHEN 0 THEN '추적안함'
         WHEN 1 THEN '수동완료'
         WHEN 2 THEN '조건부완료'
         END                                    AS 완료추적방식,
    FROM_UNIXTIME(cm.added)                     AS 등록일시
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id
WHERE c.id = @course_id
  AND (
      -- 파일 업로드 리소스 중 동영상 파일이 있는 것
      (m.name = 'resource' AND EXISTS (
          SELECT 1 FROM mdl_files f2
          JOIN mdl_context ctx2 ON f2.contextid = ctx2.id
          WHERE ctx2.contextlevel = 70 AND ctx2.instanceid = cm.id
            AND f2.filename <> '.' AND f2.filesize > 0
            AND (f2.mimetype LIKE 'video/%'
              OR f2.filename LIKE '%.mp4'
              OR f2.filename LIKE '%.avi'
              OR f2.filename LIKE '%.wmv'
              OR f2.filename LIKE '%.flv'
              OR f2.filename LIKE '%.mkv'
              OR f2.filename LIKE '%.webm'
              OR f2.filename LIKE '%.mov')
      ))
      -- URL 중 동영상 관련 (YouTube, Vimeo 등)
      OR (m.name = 'url' AND EXISTS (
          SELECT 1 FROM mdl_url u2
          WHERE u2.id = cm.instance
            AND (u2.externalurl LIKE '%youtube%'
              OR u2.externalurl LIKE '%youtu.be%'
              OR u2.externalurl LIKE '%vimeo%'
              OR u2.externalurl LIKE '%.mp4%'
              OR u2.externalurl LIKE '%video%'
              OR u2.externalurl LIKE '%panopto%'
              OR u2.externalurl LIKE '%kaltura%')
      ))
      -- SCORM 패키지 (대부분 동영상 기반 학습)
      OR m.name = 'scorm'
      -- H5P 인터랙티브 콘텐츠 (동영상 포함 가능)
      OR m.name = 'h5pactivity'
      -- LTI 외부 도구 (동영상 플랫폼 연동)
      OR m.name = 'lti'
  )
ORDER BY cs.section, FIND_IN_SET(cm.id, cs.sequence);


-- 7-3. 특정 과목 동영상 학습 현황 (학생별)
-- 동영상 콘텐츠에 대한 학생별 학습 완료 + 접근 이력
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    COALESCE(cs.name,
             CONCAT(cs.section, '주차'))        AS 주차명,
    cm.id                                       AS cmid,
    m.name                                      AS 모듈타입,
    CASE m.name
        WHEN 'resource' THEN (SELECT name FROM mdl_resource WHERE id = cm.instance)
        WHEN 'url'      THEN (SELECT name FROM mdl_url      WHERE id = cm.instance)
        WHEN 'scorm'    THEN (SELECT name FROM mdl_scorm    WHERE id = cm.instance)
        WHEN 'h5pactivity' THEN (SELECT name FROM mdl_h5pactivity WHERE id = cm.instance)
        WHEN 'lti'      THEN (SELECT name FROM mdl_lti      WHERE id = cm.instance)
        ELSE CONCAT('[', m.name, '] ', cm.instance)
    END                                         AS 콘텐츠명,
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    -- 완료 상태
    CASE COALESCE(cmc.completionstate, 0)
         WHEN 0 THEN '미완료'
         WHEN 1 THEN '완료'
         WHEN 2 THEN '합격완료'
         WHEN 3 THEN '불합격완료'
         END                                    AS 완료상태,
    CASE WHEN cmc.timemodified IS NOT NULL
         THEN FROM_UNIXTIME(cmc.timemodified)
         ELSE NULL END                          AS 완료일시,
    -- 접근 횟수 (로그 기반)
    (SELECT COUNT(*)
     FROM mdl_logstore_standard_log l
     WHERE l.contextinstanceid = cm.id
       AND l.contextlevel = 70
       AND l.userid = u.id
       AND l.action = 'viewed')                 AS 조회수,
    -- 최초 접근
    (SELECT FROM_UNIXTIME(MIN(l.timecreated))
     FROM mdl_logstore_standard_log l
     WHERE l.contextinstanceid = cm.id
       AND l.contextlevel = 70
       AND l.userid = u.id
       AND l.action = 'viewed')                 AS 최초접근일시,
    -- 최근 접근
    (SELECT FROM_UNIXTIME(MAX(l.timecreated))
     FROM mdl_logstore_standard_log l
     WHERE l.contextinstanceid = cm.id
       AND l.contextlevel = 70
       AND l.userid = u.id
       AND l.action = 'viewed')                 AS 최근접근일시
FROM mdl_course c
JOIN mdl_course_sections cs ON cs.course = c.id
JOIN mdl_course_modules cm  ON cm.section = cs.id AND cm.course = c.id
JOIN mdl_modules m          ON cm.module = m.id
-- 수강생 전원
CROSS JOIN (
    SELECT DISTINCT u2.id, u2.username, u2.lastname, u2.firstname
    FROM mdl_user_enrolments ue2
    JOIN mdl_enrol e2        ON ue2.enrolid = e2.id
    JOIN mdl_user u2         ON ue2.userid = u2.id
    JOIN mdl_role_assignments ra2 ON ra2.userid = u2.id
    JOIN mdl_context ctx2    ON ra2.contextid = ctx2.id
                             AND ctx2.contextlevel = 50
                             AND ctx2.instanceid = e2.courseid
    JOIN mdl_role r2         ON ra2.roleid = r2.id AND r2.shortname = 'student'
    WHERE e2.courseid = @course_id
      AND u2.deleted = 0 AND ue2.status = 0
) u
LEFT JOIN mdl_course_modules_completion cmc
    ON cmc.coursemoduleid = cm.id AND cmc.userid = u.id
WHERE c.id = @course_id
  AND cm.visible = 1
  AND (
      (m.name = 'resource' AND EXISTS (
          SELECT 1 FROM mdl_files f2
          JOIN mdl_context ctx2 ON f2.contextid = ctx2.id
          WHERE ctx2.contextlevel = 70 AND ctx2.instanceid = cm.id
            AND f2.filename <> '.' AND f2.filesize > 0
            AND (f2.mimetype LIKE 'video/%'
              OR f2.filename LIKE '%.mp4' OR f2.filename LIKE '%.avi'
              OR f2.filename LIKE '%.wmv' OR f2.filename LIKE '%.webm'
              OR f2.filename LIKE '%.mov')
      ))
      OR (m.name = 'url' AND EXISTS (
          SELECT 1 FROM mdl_url u2
          WHERE u2.id = cm.instance
            AND (u2.externalurl LIKE '%youtube%'
              OR u2.externalurl LIKE '%youtu.be%'
              OR u2.externalurl LIKE '%vimeo%'
              OR u2.externalurl LIKE '%.mp4%'
              OR u2.externalurl LIKE '%video%'
              OR u2.externalurl LIKE '%panopto%'
              OR u2.externalurl LIKE '%kaltura%')
      ))
      OR m.name = 'scorm'
      OR m.name = 'h5pactivity'
      OR m.name = 'lti'
  )
ORDER BY cs.section, FIND_IN_SET(cm.id, cs.sequence), u.lastname, u.firstname;


-- 7-4. SCORM 학습 상세 추적 (동영상 기반 SCORM 패키지)
-- SCORM의 SCO별 학습 시간, 점수, 완료 상태 등 상세 추적 데이터
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    cs.section                                  AS 주차번호,
    sc.name                                     AS SCORM명,
    sco.id                                      AS sco_id,
    sco.title                                   AS SCO제목,
    sco.sortorder                               AS 정렬순서,
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    -- 시도 번호
    sst_attempt.value                           AS 시도번호,
    -- 완료 상태
    sst_status.value                            AS 학습상태,
    -- 점수
    sst_score.value                             AS 점수,
    -- 총 학습 시간
    sst_time.value                              AS 총학습시간,
    -- 세션 시간
    sst_session.value                           AS 세션시간,
    -- 진행 상태 (cmi.core.lesson_status 또는 cmi.completion_status)
    COALESCE(sst_complete.value,
             sst_status.value)                  AS 진행상태
FROM mdl_scorm sc
JOIN mdl_course c           ON sc.course = c.id
JOIN mdl_course_modules cm  ON cm.instance = sc.id AND cm.course = c.id
JOIN mdl_modules mo         ON cm.module = mo.id AND mo.name = 'scorm'
JOIN mdl_course_sections cs ON cm.section = cs.id
JOIN mdl_scorm_scoes sco    ON sco.scorm = sc.id AND sco.scormtype <> ''
-- 수강생 전원
CROSS JOIN (
    SELECT DISTINCT u2.id, u2.username, u2.lastname, u2.firstname
    FROM mdl_user_enrolments ue2
    JOIN mdl_enrol e2        ON ue2.enrolid = e2.id
    JOIN mdl_user u2         ON ue2.userid = u2.id
    JOIN mdl_role_assignments ra2 ON ra2.userid = u2.id
    JOIN mdl_context ctx2    ON ra2.contextid = ctx2.id
                             AND ctx2.contextlevel = 50
                             AND ctx2.instanceid = e2.courseid
    JOIN mdl_role r2         ON ra2.roleid = r2.id AND r2.shortname = 'student'
    WHERE e2.courseid = @course_id
      AND u2.deleted = 0 AND ue2.status = 0
) u
LEFT JOIN mdl_scorm_scoes_track sst_attempt
    ON sst_attempt.scoid = sco.id AND sst_attempt.userid = u.id
    AND sst_attempt.element = 'x.start.time'
LEFT JOIN mdl_scorm_scoes_track sst_status
    ON sst_status.scoid = sco.id AND sst_status.userid = u.id
    AND sst_status.element = 'cmi.core.lesson_status'
    AND sst_status.attempt = COALESCE(sst_attempt.attempt, 1)
LEFT JOIN mdl_scorm_scoes_track sst_score
    ON sst_score.scoid = sco.id AND sst_score.userid = u.id
    AND sst_score.element = 'cmi.core.score.raw'
    AND sst_score.attempt = COALESCE(sst_attempt.attempt, 1)
LEFT JOIN mdl_scorm_scoes_track sst_time
    ON sst_time.scoid = sco.id AND sst_time.userid = u.id
    AND sst_time.element = 'cmi.core.total_time'
    AND sst_time.attempt = COALESCE(sst_attempt.attempt, 1)
LEFT JOIN mdl_scorm_scoes_track sst_session
    ON sst_session.scoid = sco.id AND sst_session.userid = u.id
    AND sst_session.element = 'cmi.core.session_time'
    AND sst_session.attempt = COALESCE(sst_attempt.attempt, 1)
LEFT JOIN mdl_scorm_scoes_track sst_complete
    ON sst_complete.scoid = sco.id AND sst_complete.userid = u.id
    AND sst_complete.element = 'cmi.completion_status'
    AND sst_complete.attempt = COALESCE(sst_attempt.attempt, 1)
WHERE c.id = @course_id
ORDER BY cs.section, sc.id, sco.sortorder, u.lastname, u.firstname;


-- 7-5. 과제 + 동영상 학습 종합 요약 (학생별)
-- 학생 1인당 1행으로 과제 제출률 + 동영상 학습률 요약
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    -- === 과제 영역 ===
    (SELECT COUNT(*)
     FROM mdl_assign a2
     WHERE a2.course = c.id)                    AS 전체과제수,
    (SELECT COUNT(DISTINCT sub2.assignment)
     FROM mdl_assign_submission sub2
     JOIN mdl_assign a2 ON sub2.assignment = a2.id
     WHERE a2.course = c.id
       AND sub2.userid = u.id
       AND sub2.status = 'submitted'
       AND sub2.latest = 1)                     AS 제출과제수,
    CASE WHEN (SELECT COUNT(*) FROM mdl_assign a2 WHERE a2.course = c.id) > 0
         THEN ROUND(
              (SELECT COUNT(DISTINCT sub2.assignment)
               FROM mdl_assign_submission sub2
               JOIN mdl_assign a2 ON sub2.assignment = a2.id
               WHERE a2.course = c.id
                 AND sub2.userid = u.id
                 AND sub2.status = 'submitted'
                 AND sub2.latest = 1)
              * 100.0
              / (SELECT COUNT(*) FROM mdl_assign a2 WHERE a2.course = c.id), 1)
         ELSE NULL END                          AS 과제제출률_퍼센트,
    -- 과제 평균 점수
    (SELECT ROUND(AVG(ag2.grade), 2)
     FROM mdl_assign_grades ag2
     JOIN mdl_assign a3 ON ag2.assignment = a3.id
     WHERE a3.course = c.id
       AND ag2.userid = u.id
       AND ag2.grade >= 0)                      AS 과제평균점수,
    -- 지각 과제 수
    (SELECT COUNT(DISTINCT sub3.assignment)
     FROM mdl_assign_submission sub3
     JOIN mdl_assign a4 ON sub3.assignment = a4.id
     WHERE a4.course = c.id
       AND sub3.userid = u.id
       AND sub3.latest = 1
       AND sub3.status = 'submitted'
       AND a4.duedate > 0
       AND sub3.timemodified > a4.duedate)      AS 지각과제수,
    -- === 동영상 영역 ===
    -- 동영상 콘텐츠 수 (resource(video), url(video), scorm, h5p, lti)
    (SELECT COUNT(DISTINCT cm2.id)
     FROM mdl_course_modules cm2
     JOIN mdl_modules m2 ON cm2.module = m2.id
     WHERE cm2.course = c.id AND cm2.visible = 1
       AND (
           m2.name IN ('scorm', 'h5pactivity', 'lti')
           OR (m2.name = 'resource' AND EXISTS (
               SELECT 1 FROM mdl_files f3
               JOIN mdl_context ctx3 ON f3.contextid = ctx3.id
               WHERE ctx3.contextlevel = 70 AND ctx3.instanceid = cm2.id
                 AND f3.filename <> '.' AND f3.filesize > 0
                 AND (f3.mimetype LIKE 'video/%'
                   OR f3.filename LIKE '%.mp4'
                   OR f3.filename LIKE '%.webm'
                   OR f3.filename LIKE '%.mov')
           ))
           OR (m2.name = 'url' AND EXISTS (
               SELECT 1 FROM mdl_url u3
               WHERE u3.id = cm2.instance
                 AND (u3.externalurl LIKE '%youtube%'
                   OR u3.externalurl LIKE '%youtu.be%'
                   OR u3.externalurl LIKE '%vimeo%'
                   OR u3.externalurl LIKE '%panopto%'
                   OR u3.externalurl LIKE '%kaltura%')
           ))
       ))                                       AS 동영상콘텐츠수,
    -- 동영상 완료 수
    (SELECT COUNT(DISTINCT cm2.id)
     FROM mdl_course_modules cm2
     JOIN mdl_modules m2 ON cm2.module = m2.id
     JOIN mdl_course_modules_completion cmc2
         ON cmc2.coursemoduleid = cm2.id AND cmc2.userid = u.id
     WHERE cm2.course = c.id AND cm2.visible = 1
       AND cmc2.completionstate > 0
       AND (
           m2.name IN ('scorm', 'h5pactivity', 'lti')
           OR (m2.name = 'resource' AND EXISTS (
               SELECT 1 FROM mdl_files f3
               JOIN mdl_context ctx3 ON f3.contextid = ctx3.id
               WHERE ctx3.contextlevel = 70 AND ctx3.instanceid = cm2.id
                 AND f3.filename <> '.' AND f3.filesize > 0
                 AND (f3.mimetype LIKE 'video/%'
                   OR f3.filename LIKE '%.mp4'
                   OR f3.filename LIKE '%.webm'
                   OR f3.filename LIKE '%.mov')
           ))
           OR (m2.name = 'url' AND EXISTS (
               SELECT 1 FROM mdl_url u3
               WHERE u3.id = cm2.instance
                 AND (u3.externalurl LIKE '%youtube%'
                   OR u3.externalurl LIKE '%youtu.be%'
                   OR u3.externalurl LIKE '%vimeo%'
                   OR u3.externalurl LIKE '%panopto%'
                   OR u3.externalurl LIKE '%kaltura%')
           ))
       ))                                       AS 동영상완료수,
    -- 동영상 학습률
    CASE WHEN (SELECT COUNT(DISTINCT cm2.id)
               FROM mdl_course_modules cm2
               JOIN mdl_modules m2 ON cm2.module = m2.id
               WHERE cm2.course = c.id AND cm2.visible = 1
                 AND (m2.name IN ('scorm', 'h5pactivity', 'lti')
                   OR (m2.name = 'resource' AND EXISTS (
                       SELECT 1 FROM mdl_files f3
                       JOIN mdl_context ctx3 ON f3.contextid = ctx3.id
                       WHERE ctx3.contextlevel = 70 AND ctx3.instanceid = cm2.id
                         AND f3.filename <> '.' AND f3.filesize > 0
                         AND f3.mimetype LIKE 'video/%'))
                   OR (m2.name = 'url' AND EXISTS (
                       SELECT 1 FROM mdl_url u3
                       WHERE u3.id = cm2.instance
                         AND (u3.externalurl LIKE '%youtube%'
                           OR u3.externalurl LIKE '%youtu.be%'
                           OR u3.externalurl LIKE '%vimeo%'))))) > 0
         THEN ROUND(
              (SELECT COUNT(DISTINCT cm2.id)
               FROM mdl_course_modules cm2
               JOIN mdl_modules m2 ON cm2.module = m2.id
               JOIN mdl_course_modules_completion cmc2
                   ON cmc2.coursemoduleid = cm2.id AND cmc2.userid = u.id
               WHERE cm2.course = c.id AND cm2.visible = 1
                 AND cmc2.completionstate > 0
                 AND (m2.name IN ('scorm', 'h5pactivity', 'lti')
                   OR (m2.name = 'resource' AND EXISTS (
                       SELECT 1 FROM mdl_files f3
                       JOIN mdl_context ctx3 ON f3.contextid = ctx3.id
                       WHERE ctx3.contextlevel = 70 AND ctx3.instanceid = cm2.id
                         AND f3.filename <> '.' AND f3.filesize > 0
                         AND f3.mimetype LIKE 'video/%'))
                   OR (m2.name = 'url' AND EXISTS (
                       SELECT 1 FROM mdl_url u3
                       WHERE u3.id = cm2.instance
                         AND (u3.externalurl LIKE '%youtube%'
                           OR u3.externalurl LIKE '%youtu.be%'
                           OR u3.externalurl LIKE '%vimeo%')))))
              * 100.0
              / (SELECT COUNT(DISTINCT cm2.id)
                 FROM mdl_course_modules cm2
                 JOIN mdl_modules m2 ON cm2.module = m2.id
                 WHERE cm2.course = c.id AND cm2.visible = 1
                   AND (m2.name IN ('scorm', 'h5pactivity', 'lti')
                     OR (m2.name = 'resource' AND EXISTS (
                         SELECT 1 FROM mdl_files f3
                         JOIN mdl_context ctx3 ON f3.contextid = ctx3.id
                         WHERE ctx3.contextlevel = 70 AND ctx3.instanceid = cm2.id
                           AND f3.filename <> '.' AND f3.filesize > 0
                           AND f3.mimetype LIKE 'video/%'))
                     OR (m2.name = 'url' AND EXISTS (
                         SELECT 1 FROM mdl_url u3
                         WHERE u3.id = cm2.instance
                           AND (u3.externalurl LIKE '%youtube%'
                             OR u3.externalurl LIKE '%youtu.be%'
                             OR u3.externalurl LIKE '%vimeo%'))))), 1)
         ELSE NULL END                          AS 동영상학습률_퍼센트
FROM mdl_user_enrolments ue
JOIN mdl_enrol e    ON ue.enrolid = e.id
JOIN mdl_course c   ON e.courseid = c.id
JOIN mdl_user u     ON ue.userid = u.id
JOIN mdl_role_assignments ra ON ra.userid = u.id
JOIN mdl_context ctx_ra     ON ra.contextid = ctx_ra.id
                            AND ctx_ra.contextlevel = 50
                            AND ctx_ra.instanceid = c.id
JOIN mdl_role r             ON ra.roleid = r.id AND r.shortname = 'student'
WHERE c.id = @course_id
  AND u.deleted = 0
  AND ue.status = 0
GROUP BY c.id, c.shortname, u.id, u.username, u.lastname, u.firstname
ORDER BY u.lastname, u.firstname;


-- 5-9. 학생별 활동 참여 종합 요약 (코스 단위)
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    -- 전체 활동 수
    (SELECT COUNT(*)
     FROM mdl_course_modules cm2
     WHERE cm2.course = c.id
       AND cm2.visible = 1
       AND cm2.completion > 0)                  AS 추적대상_활동수,
    -- 완료한 활동 수
    (SELECT COUNT(*)
     FROM mdl_course_modules_completion cmc2
     JOIN mdl_course_modules cm3 ON cmc2.coursemoduleid = cm3.id
     WHERE cm3.course = c.id
       AND cmc2.userid = u.id
       AND cmc2.completionstate > 0)            AS 완료한_활동수,
    -- 과제 제출 수
    (SELECT COUNT(DISTINCT sub2.assignment)
     FROM mdl_assign_submission sub2
     JOIN mdl_assign a2 ON sub2.assignment = a2.id
     WHERE a2.course = c.id
       AND sub2.userid = u.id
       AND sub2.status = 'submitted'
       AND sub2.latest = 1)                     AS 과제제출수,
    -- 퀴즈 완료 수
    (SELECT COUNT(DISTINCT qa2.quiz)
     FROM mdl_quiz_attempts qa2
     JOIN mdl_quiz q2 ON qa2.quiz = q2.id
     WHERE q2.course = c.id
       AND qa2.userid = u.id
       AND qa2.state = 'finished'
       AND qa2.preview = 0)                     AS 퀴즈완료수,
    -- 포럼 게시글 수
    (SELECT COUNT(*)
     FROM mdl_forum_posts fp2
     JOIN mdl_forum_discussions fd2 ON fp2.discussion = fd2.id
     JOIN mdl_forum f2 ON fd2.forum = f2.id
     WHERE f2.course = c.id
       AND fp2.userid = u.id)                   AS 포럼게시글수
FROM mdl_user_enrolments ue
JOIN mdl_enrol e    ON ue.enrolid = e.id
JOIN mdl_course c   ON e.courseid = c.id
JOIN mdl_user u     ON ue.userid = u.id
WHERE u.deleted = 0
  AND ue.status = 0  -- 활성 등록만
  AND c.id > 1
ORDER BY c.id, u.lastname, u.firstname;


-- ============================================================
-- 8. 교수 배정 정보
-- ============================================================

-- 8-1. 전체 과목별 교수 배정 목록 (팀티칭 포함)
-- editingteacher(주담당), teacher(보조/팀티칭) 구분
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    c.fullname                                  AS 코스명,
    cc.name                                     AS 카테고리명,
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    u.email                                     AS 이메일,
    r.shortname                                 AS 역할코드,
    CASE r.shortname
        WHEN 'editingteacher' THEN '주담당교수'
        WHEN 'teacher'        THEN '보조교수'
        ELSE r.name
    END                                         AS 역할명,
    FROM_UNIXTIME(ra.timemodified)              AS 배정일시
FROM mdl_role_assignments ra
JOIN mdl_context ctx    ON ra.contextid = ctx.id AND ctx.contextlevel = 50  -- 50=코스레벨
JOIN mdl_course c       ON ctx.instanceid = c.id
JOIN mdl_user u         ON ra.userid = u.id
JOIN mdl_role r         ON ra.roleid = r.id
JOIN mdl_course_categories cc ON c.category = cc.id
WHERE u.deleted = 0
  AND r.shortname IN ('editingteacher', 'teacher')
ORDER BY c.id, r.shortname, u.lastname, u.firstname;


-- 8-2. 특정 과목 교수 상세 정보 (팀티칭 포함)
-- ※ WHERE c.id = @course_id 부분을 실제 코스ID로 변경하세요
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    c.fullname                                  AS 코스명,
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    u.email                                     AS 이메일,
    u.phone1                                    AS 전화번호,
    u.department                                AS 소속,
    r.shortname                                 AS 역할코드,
    CASE r.shortname
        WHEN 'editingteacher' THEN '주담당교수'
        WHEN 'teacher'        THEN '보조교수'
        ELSE r.name
    END                                         AS 역할명,
    -- 해당 교수가 이 코스에서 맡은 활동 수 (quiz, assign 등 생성자 기준)
    (SELECT COUNT(DISTINCT cm.id)
     FROM mdl_course_modules cm
     JOIN mdl_modules m ON cm.module = m.id
     WHERE cm.course = c.id
       AND m.name IN ('quiz', 'assign', 'forum', 'resource', 'page', 'url')
       AND cm.addedby = u.id)                   AS 생성활동수,
    -- 마지막 접근 시간
    (SELECT FROM_UNIXTIME(MAX(l.timecreated))
     FROM mdl_logstore_standard_log l
     WHERE l.userid = u.id
       AND l.courseid = c.id)                   AS 마지막접근
FROM mdl_role_assignments ra
JOIN mdl_context ctx    ON ra.contextid = ctx.id AND ctx.contextlevel = 50
JOIN mdl_course c       ON ctx.instanceid = c.id
JOIN mdl_user u         ON ra.userid = u.id
JOIN mdl_role r         ON ra.roleid = r.id
WHERE u.deleted = 0
  AND r.shortname IN ('editingteacher', 'teacher')
  AND c.id = @course_id
ORDER BY
    CASE r.shortname
        WHEN 'editingteacher' THEN 1
        WHEN 'teacher'        THEN 2
        ELSE 3
    END,
    u.lastname, u.firstname;


-- 8-3. 교수별 담당 과목 목록 (역할별 분리)
-- ※ WHERE u.id = @user_id 부분을 실제 사용자ID로 변경하세요
SELECT
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    c.fullname                                  AS 코스명,
    cc.name                                     AS 카테고리명,
    r.shortname                                 AS 역할코드,
    CASE r.shortname
        WHEN 'editingteacher' THEN '주담당교수'
        WHEN 'teacher'        THEN '보조교수'
    END                                         AS 역할명,
    c.format                                    AS 코스포맷,
    c.visible                                   AS 표시여부,
    FROM_UNIXTIME(c.startdate)                  AS 시작일,
    CASE WHEN c.enddate > 0
         THEN FROM_UNIXTIME(c.enddate)
         ELSE NULL END                          AS 종료일,
    -- 수강생 수
    (SELECT COUNT(DISTINCT ue2.userid)
     FROM mdl_user_enrolments ue2
     JOIN mdl_enrol e2 ON ue2.enrolid = e2.id
     JOIN mdl_user u2 ON ue2.userid = u2.id
     WHERE e2.courseid = c.id
       AND u2.deleted = 0
       AND ue2.status = 0)                      AS 수강생수
FROM mdl_role_assignments ra
JOIN mdl_context ctx    ON ra.contextid = ctx.id AND ctx.contextlevel = 50
JOIN mdl_course c       ON ctx.instanceid = c.id
JOIN mdl_user u         ON ra.userid = u.id
JOIN mdl_role r         ON ra.roleid = r.id
JOIN mdl_course_categories cc ON c.category = cc.id
WHERE u.deleted = 0
  AND r.shortname IN ('editingteacher', 'teacher')
  AND u.id = @user_id
ORDER BY c.startdate DESC, r.shortname;


-- 8-4. 과목별 주담당교수 + 보조교수 GROUP_CONCAT 요약
-- 팀티칭 과목을 한 행에 모든 교수 목록으로 표시
SELECT
    c.id                                        AS course_id,
    c.shortname                                 AS 코스약칭,
    c.fullname                                  AS 코스명,
    cc.name                                     AS 카테고리명,
    -- 주담당교수 목록 (editingteacher)
    GROUP_CONCAT(
        DISTINCT CASE WHEN r.shortname = 'editingteacher'
            THEN CONCAT(u.lastname, u.firstname, '(', u.email, ')')
        END SEPARATOR ', '
    )                                           AS 주담당교수목록,
    -- 보조교수 목록 (teacher)
    GROUP_CONCAT(
        DISTINCT CASE WHEN r.shortname = 'teacher'
            THEN CONCAT(u.lastname, u.firstname, '(', u.email, ')')
        END SEPARATOR ', '
    )                                           AS 보조교수목록,
    -- 전체 교수 수
    COUNT(DISTINCT CASE WHEN r.shortname IN ('editingteacher', 'teacher')
        THEN u.id END)                          AS 총교수수,
    -- 수강생 수
    (SELECT COUNT(DISTINCT ue2.userid)
     FROM mdl_user_enrolments ue2
     JOIN mdl_enrol e2 ON ue2.enrolid = e2.id
     JOIN mdl_user u2 ON ue2.userid = u2.id
     WHERE e2.courseid = c.id
       AND u2.deleted = 0
       AND ue2.status = 0)                      AS 수강생수,
    FROM_UNIXTIME(c.startdate)                  AS 시작일
FROM mdl_course c
JOIN mdl_course_categories cc ON c.category = cc.id
JOIN mdl_context ctx    ON ctx.instanceid = c.id AND ctx.contextlevel = 50
LEFT JOIN mdl_role_assignments ra ON ra.contextid = ctx.id
LEFT JOIN mdl_role r          ON ra.roleid = r.id
LEFT JOIN mdl_user u          ON ra.userid = u.id AND u.deleted = 0
WHERE c.id > 1
GROUP BY c.id, c.shortname, c.fullname, cc.name, c.startdate
ORDER BY c.id;


-- 8-5. 교수별 연간 담당 과목 수 + 수강생 수 요약
-- ※ WHERE 절의 연도 조건을 조정하세요
SELECT
    u.id                                        AS user_id,
    u.username                                  AS 사용자ID,
    u.lastname                                  AS 성,
    u.firstname                                 AS 이름,
    u.department                                AS 소속,
    -- 주담당 과목 수
    COUNT(DISTINCT CASE WHEN r.shortname = 'editingteacher'
        THEN c.id END)                          AS 주담당과목수,
    -- 보조 과목 수
    COUNT(DISTINCT CASE WHEN r.shortname = 'teacher'
        THEN c.id END)                          AS 보조과목수,
    -- 총 담당 과목 수
    COUNT(DISTINCT c.id)                        AS 총담당과목수,
    -- 총 수강생 수 (중복 제외 - 같은 학생이 여러 과목에 있을 수 있음)
    (SELECT COUNT(DISTINCT ue2.userid)
     FROM mdl_user_enrolments ue2
     JOIN mdl_enrol e2 ON ue2.enrolid = e2.id
     JOIN mdl_user u2 ON ue2.userid = u2.id
     WHERE e2.courseid IN (
         SELECT ctx2.instanceid
         FROM mdl_context ctx2
         JOIN mdl_role_assignments ra2 ON ra2.contextid = ctx2.id
         JOIN mdl_role r2 ON ra2.roleid = r2.id
         WHERE ctx2.contextlevel = 50
           AND ra2.userid = u.id
           AND r2.shortname IN ('editingteacher', 'teacher')
     )
     AND u2.deleted = 0 AND ue2.status = 0)     AS 총수강생수_고유
FROM mdl_role_assignments ra
JOIN mdl_context ctx    ON ra.contextid = ctx.id AND ctx.contextlevel = 50
JOIN mdl_course c       ON ctx.instanceid = c.id
JOIN mdl_user u         ON ra.userid = u.id
JOIN mdl_role r         ON ra.roleid = r.id
WHERE u.deleted = 0
  AND r.shortname IN ('editingteacher', 'teacher')
  AND c.startdate >= UNIX_TIMESTAMP('2026-01-01')   -- 연도 조건
  AND c.startdate <  UNIX_TIMESTAMP('2027-01-01')
GROUP BY u.id, u.username, u.lastname, u.firstname, u.department
ORDER BY COUNT(DISTINCT c.id) DESC, u.lastname;
