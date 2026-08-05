# AGENTS.md

## Repository Purpose

Moodle LMS 데이터 마이그레이션을 위한 SQL 쿼리 모음. Moodle DB에서 자율강좌 관련 데이터를 추출한다. 코드 빌드/테스트 없음 — SQL 파일과 문서만 포함.

## Directory Structure

- `01.reference/moodle_database_schema_reference.md` — Moodle 4.x/5.x DB 스키마 레퍼런스
- `02.schema/moodle_db_schema.html` — DB 스키마 시각화
- `03.sql/moodle_data_queries.sql` — 쿼리 모음 (섹션 1~13, 이관용 포함)

## SQL Conventions

- **MySQL 문법만 사용** (FROM_UNIXTIME, FIND_IN_SET, GROUP_CONCAT 등)
- 테이블 접두사: `mdl_`
- 컬럼 별칭은 **한글** 사용 (AS 코스명, AS 주차번호 등)
- 특정 과목 조회: `WHERE c.id = @course_id` 플레이스홀더 사용
- 쿼리 번호 체계: `섹션-순번` (예: 5-7, 7-3)

## Critical Filters (easily missed)

- `c.id > 1` — id=1은 사이트 홈(프론트페이지)이므로 항상 제외
- `u.deleted = 0` — 삭제된 사용자 항상 제외
- 학생 역할: `r.shortname = 'student'` (contextlevel=50)
- 파일 조회: `f.filename <> '.'`로 디렉토리 엔트리 제외
- 퀴즈 미리보기 제외: `qa.preview = 0`

## Moodle Context Levels

10=System, 30=User, 40=CourseCategory, **50=Course**, 70=Module, 80=Block

## 자율강좌 구분 기준

미확정 — 현재 `requested=1` 또는 `cc.name LIKE '%자율%'` 사용. 실제 DB 확인 필요.

## 파일 저장 경로

`mdl_files`의 `contenthash` 기반: `LEFT(hash,2)/SUBSTRING(hash,3,2)/hash`

## 관련 문서

- `CLAUDE.md` — 상세한 SQL 컨벤션 및 스키마 참고
- 쿼리 수정 시 `03.sql/moodle_data_queries.sql`의 섹션 주석 참조
