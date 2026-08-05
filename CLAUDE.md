# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Moodle LMS 데이터 마이그레이션 프로젝트. Moodle DB에서 자율강좌(교수 직접 생성 과목) 관련 데이터를 체계적으로 추출하기 위한 SQL 쿼리 모음과 DB 스키마 참조 문서를 관리한다.

## Directory Structure

- `01.reference/` — Moodle DB 스키마 레퍼런스 문서
  - `moodle_database_schema_reference.md` — Moodle 4.x/5.x DB 스키마 레퍼런스 (460+ 테이블 중 주요 영역)
- `02.schema/` — DB 스키마 시각화
  - `moodle_db_schema.html` — DB 스키마 시각화 HTML 문서
- `03.sql/` — 데이터 추출 쿼리
  - `moodle_data_queries.sql` — 쿼리 모음 (섹션 1~13, 자율강좌 정보 → LMS/LXP 이관용 추출까지)

## Section Map (moodle_data_queries.sql)

- 1. 자율강좌 정보 / 2. 수강신청 / 3. 주차·회차 구조 / 4. 모듈 콘텐츠 정보
- 5. 학생 참여 / 6. 주차별 콘텐츠+학습·출석 / 7. 과제·동영상 학습 / 8. 교수 배정
- 9. 이관용 콘텐츠 본문 전체 추출 (LEFT 잘림 없음)
- 10. 퀴즈 문제은행 (Moodle 4.x question_references 경유)
- 11. 성적부 Gradebook (카테고리/항목/최종성적/스케일)
- 12. 콘텐츠 패키지 (SCORM/H5P/Book/Lesson)
- 13. 그룹/완료기준/접근제한/배지/사용자 상세

## SQL Query Conventions

- **MySQL 기준** 문법 사용 (FROM_UNIXTIME, FIND_IN_SET, GROUP_CONCAT 등)
- 테이블 접두사: `mdl_` (Moodle 기본 prefix)
- 컬럼 별칭은 **한글** 사용 (AS 코스명, AS 주차번호 등)
- 특정 과목 조회 쿼리는 `WHERE c.id = @course_id` 플레이스홀더 사용
- `c.id > 1` — id=1은 사이트 홈(프론트페이지)이므로 항상 제외
- `u.deleted = 0` — 삭제된 사용자 항상 제외
- 학생 역할 필터: `r.shortname = 'student'` (contextlevel=50, 코스레벨)
- 타임스탬프는 Unix epoch → `FROM_UNIXTIME()` 변환
- 파일 조회 시 `f.filename <> '.'`로 디렉토리 엔트리 제외
- 쿼리 번호 체계: `섹션-순번` (예: 5-7, 7-3)

## Moodle Context Levels

쿼리 작성 시 자주 사용되는 contextlevel 값:
- 10=System, 30=User, 40=CourseCategory, 50=Course, 70=Module, 80=Block

## File Storage (mdl_files)

Moodle 파일은 `mdl_files` + `mdl_context`로 조회. 핵심 필터 패턴:
- `component` — 파일 소유 플러그인 (예: `mod_assign`, `assignsubmission_file`, `assignfeedback_file`)
- `filearea` — 파일 영역 (예: `introattachment`, `submission_files`, `feedback_files`)
- `contenthash` 기반 실제 저장 경로: `LEFT(hash,2)/SUBSTRING(hash,3,2)/hash`

## 자율강좌 구분 기준

아직 미확정. `requested=1` 또는 카테고리명 기준(`cc.name LIKE '%자율%'`) — 실제 DB 확인 필요.
