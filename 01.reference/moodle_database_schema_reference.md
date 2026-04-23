# Moodle LMS Database Schema Reference

> Based on Moodle 4.x/5.x schema. Table prefix `mdl_` is omitted (configurable at install).
> The Moodle database contains ~460+ tables. This reference covers the major functional areas.

---

## 1. CORE CONFIGURATION TABLES

### config
Stores Moodle site-wide configuration variables.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| name | VARCHAR(255) | No | - | Configuration variable name (unique) |
| value | LONGTEXT | Yes | null | Configuration variable value |

### config_plugins
Stores configuration for individual plugins (`plugin` + `name` is unique).

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| plugin | VARCHAR(100) | No | - | Plugin frankenstyle name |
| name | VARCHAR(100) | No | - | Setting name |
| value | LONGTEXT | Yes | null | Setting value |

### modules
Registry of all activity modules installed on the site.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| name | VARCHAR(20) | No | - | Module name (e.g. 'assign', 'quiz', 'forum') |
| cron | BIGINT | No | 0 | Cron interval in seconds |
| lastcron | BIGINT | No | 0 | Timestamp of last cron run |
| search | VARCHAR(255) | No | - | Search-related data |
| visible | BIT | No | 1 | Whether module is enabled (1=visible) |

---

## 2. USER / AUTHENTICATION / ROLE TABLES

### user
Core user accounts table. One row per user.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| auth | VARCHAR(20) | No | 'manual' | Authentication plugin (manual, ldap, saml2, etc.) |
| confirmed | BIT | No | 0 | Email confirmed (0=no, 1=yes) |
| policyagreed | BIT | No | 0 | Site policy accepted |
| deleted | BIT | No | 0 | Soft-deleted flag |
| suspended | BIT | No | 0 | Account suspended (prevents login) |
| mnethostid | BIGINT | No | 0 | MNet host ID (FK to mnet_host) |
| username | VARCHAR(100) | No | - | Login username (unique per mnethostid) |
| password | VARCHAR(255) | No | - | Hashed password |
| idnumber | VARCHAR(255) | No | - | External ID number |
| firstname | VARCHAR(100) | No | - | First name |
| lastname | VARCHAR(100) | No | - | Last name |
| email | VARCHAR(100) | No | - | Email address |
| emailstop | BIT | No | 0 | Disable email flag |
| phone1 | VARCHAR(20) | No | - | Primary phone |
| phone2 | VARCHAR(20) | No | - | Secondary phone |
| institution | VARCHAR(255) | No | - | Institution name |
| department | VARCHAR(255) | No | - | Department name |
| address | VARCHAR(255) | No | - | Street address |
| city | VARCHAR(120) | No | - | City |
| country | VARCHAR(2) | No | - | ISO country code |
| lang | VARCHAR(30) | No | 'en' | Preferred language |
| calendartype | VARCHAR(30) | No | 'gregorian' | Calendar type preference |
| theme | VARCHAR(50) | No | - | User-level theme override |
| timezone | VARCHAR(100) | No | '99' | Timezone (99=server default) |
| firstaccess | BIGINT | No | 0 | First login Unix timestamp |
| lastaccess | BIGINT | No | 0 | Last access Unix timestamp |
| lastlogin | BIGINT | No | 0 | Previous login timestamp |
| currentlogin | BIGINT | No | 0 | Current session login timestamp |
| lastip | VARCHAR(45) | No | - | Last known IP address |
| secret | VARCHAR(15) | No | - | Secret for form validation |
| picture | BIGINT | No | 0 | Profile picture revision (0=none) |
| url | VARCHAR(255) | No | - | Personal website URL |
| description | LONGTEXT | Yes | null | User biography/description |
| descriptionformat | TINYINT | No | 1 | Format of description field |
| mailformat | BIT | No | 1 | Email format (0=plain, 1=HTML) |
| maildigest | BIT | No | 0 | Email digest mode |
| maildisplay | TINYINT | No | 2 | Email visibility to others |
| autosubscribe | BIT | No | 1 | Auto-subscribe to forums posted in |
| trackforums | BIT | No | 0 | Track unread forum posts |
| trustbitmask | BIGINT | No | 0 | Trusted content bitmask |
| imagealt | VARCHAR(255) | Yes | null | Alt text for profile image |
| lastnamephonetic | VARCHAR(255) | Yes | null | Phonetic last name |
| firstnamephonetic | VARCHAR(255) | Yes | null | Phonetic first name |
| middlename | VARCHAR(255) | Yes | null | Middle name |
| alternatename | VARCHAR(255) | Yes | null | Alternate/preferred name |
| timecreated | BIGINT | No | 0 | Account creation timestamp |
| timemodified | BIGINT | No | 0 | Last modification timestamp |
| moodlenetprofile | VARCHAR(255) | Yes | null | Moodle.net profile URL |

### user_info_field
Custom user profile field definitions.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| shortname | VARCHAR(255) | No | - | Internal field name |
| name | VARCHAR(255) | No | - | Display name |
| datatype | VARCHAR(255) | No | - | Field type (text, textarea, checkbox, menu, datetime) |
| description | LONGTEXT | Yes | null | Field description |
| categoryid | BIGINT | No | - | FK to user_info_category |
| sortorder | BIGINT | No | - | Display order |
| required | BIT | No | 0 | Required field flag |
| locked | BIT | No | 0 | Locked (non-editable by user) |
| visible | SMALLINT | No | - | Visibility level |
| defaultdata | LONGTEXT | Yes | null | Default value |
| param1-5 | LONGTEXT | Yes | null | Type-specific parameters |

### user_info_data
Stores values for custom user profile fields.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| userid | BIGINT | No | - | FK to user.id |
| fieldid | BIGINT | No | - | FK to user_info_field.id |
| data | LONGTEXT | Yes | null | Field value |
| dataformat | TINYINT | No | 0 | Format of data field |

### role
Role definitions (Manager, Teacher, Student, etc.).

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| name | VARCHAR(255) | No | '' | Display name (empty = auto-localised) |
| shortname | VARCHAR(100) | No | '' | Machine name (manager, editingteacher, teacher, student, guest) |
| description | LONGTEXT | Yes | null | Role description |
| sortorder | BIGINT | No | 0 | Display order |
| archetype | VARCHAR(30) | No | '' | Role archetype (manager, coursecreator, editingteacher, teacher, student, guest, user, frontpage) |

### context
Defines the hierarchical scope/context for permissions. Every permission check references a context.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| contextlevel | BIGINT | No | - | Context type: 10=System, 30=User, 40=CourseCategory, 50=Course, 70=Module, 80=Block |
| instanceid | BIGINT | No | - | ID of the instance (course.id when contextlevel=50, etc.) |
| path | VARCHAR(255) | Yes | null | Hierarchy path (e.g. /1/3/15) |
| depth | TINYINT | No | - | Nesting depth |
| locked | TINYINT | No | 0 | Whether context and children are locked |

### role_assignments
Links users to roles within specific contexts.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| roleid | BIGINT | No | - | FK to role.id |
| contextid | BIGINT | No | - | FK to context.id |
| userid | BIGINT | No | - | FK to user.id |
| timemodified | BIGINT | No | - | Last modification timestamp |
| modifierid | BIGINT | No | - | User who made the assignment |
| component | VARCHAR(100) | No | '' | Plugin responsible (empty = manual) |
| itemid | BIGINT | No | 0 | Enrolment/auth instance ID |
| sortorder | BIGINT | No | 0 | Display order |

### role_capabilities
Maps capabilities (permissions) to roles within contexts.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| contextid | BIGINT | No | - | FK to context.id |
| roleid | BIGINT | No | - | FK to role.id |
| capability | VARCHAR(255) | No | - | Capability string (e.g. mod/assign:submit) |
| permission | BIGINT | No | 0 | -1=Prohibit, 0=Not set, 1=Allow, -1000=Prevent |
| timemodified | BIGINT | No | - | Modification timestamp |
| modifierid | BIGINT | No | - | User who set it |

### user_preferences
Key-value store for per-user preferences.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| userid | BIGINT | No | - | FK to user.id |
| name | VARCHAR(255) | No | - | Preference key |
| value | VARCHAR(1333) | No | - | Preference value |

### user_lastaccess
Per-course last-access tracking for each user.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| userid | BIGINT | No | - | FK to user.id |
| courseid | BIGINT | No | - | FK to course.id |
| timeaccess | BIGINT | No | 0 | Last access Unix timestamp |

---

## 3. COURSE-RELATED TABLES

### course
Core course records.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| category | BIGINT | No | - | FK to course_categories.id |
| sortorder | BIGINT | No | - | Global sort order |
| fullname | VARCHAR(254) | No | - | Full course name |
| shortname | VARCHAR(255) | No | - | Short course name |
| idnumber | VARCHAR(100) | No | - | External ID number |
| summary | LONGTEXT | Yes | null | Course description/summary |
| summaryformat | TINYINT | No | 0 | Summary text format |
| format | VARCHAR(21) | No | 'topics' | Course format (topics, weeks, social, singleactivity) |
| showgrades | TINYINT | No | 1 | Show gradebook to students |
| newsitems | MEDIUMINT | No | 1 | Number of announcements to show |
| startdate | BIGINT | No | 0 | Course start Unix timestamp |
| enddate | BIGINT | No | 0 | Course end Unix timestamp |
| relativedatesmode | BIT | No | 0 | Use relative dates |
| marker | BIGINT | No | 0 | Highlighted section number |
| maxbytes | BIGINT | No | 0 | Max upload file size |
| legacyfiles | SMALLINT | No | 0 | Legacy course files mode |
| showreports | SMALLINT | No | 0 | Show activity reports to students |
| visible | BIT | No | 1 | Course visibility |
| visibleold | BIT | No | 1 | Visibility before parent category hidden |
| downloadcontent | BIT | Yes | null | Allow content download |
| groupmode | SMALLINT | No | 0 | 0=No groups, 1=Separate, 2=Visible |
| groupmodeforce | SMALLINT | No | 0 | Force group mode on all activities |
| defaultgroupingid | BIGINT | No | 0 | Default grouping |
| lang | VARCHAR(30) | No | '' | Forced course language |
| calendartype | VARCHAR(30) | No | '' | Calendar type |
| theme | VARCHAR(50) | No | '' | Course theme override |
| timecreated | BIGINT | No | 0 | Creation timestamp |
| timemodified | BIGINT | No | 0 | Modification timestamp |
| requested | BIT | No | 0 | Created via course request |
| enablecompletion | BIT | No | 0 | Enable completion tracking |
| completionnotify | BIT | No | 0 | Notify on course completion |
| cacherev | BIGINT | No | 0 | Content cache revision counter |
| originalcourseid | BIGINT | Yes | null | Source course ID if restored from backup |
| showactivitydates | BIT | No | 0 | Show activity dates |
| showcompletionconditions | BIT | Yes | null | Show completion conditions on course page |

### course_categories
Hierarchical course categories.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| name | VARCHAR(255) | No | - | Category name |
| idnumber | VARCHAR(100) | Yes | null | External ID |
| description | LONGTEXT | Yes | null | Description text |
| descriptionformat | TINYINT | No | 0 | Description format |
| parent | BIGINT | No | 0 | FK to course_categories.id (0=top-level) |
| sortorder | BIGINT | No | 0 | Sort order |
| coursecount | BIGINT | No | 0 | Number of courses |
| visible | BIT | No | 1 | Visibility flag |
| visibleold | BIT | No | 1 | Visibility before parent hidden |
| timemodified | BIGINT | No | 0 | Modification timestamp |
| depth | BIGINT | No | 0 | Nesting depth |
| path | VARCHAR(255) | No | - | Hierarchy path (e.g. /1/5) |
| theme | VARCHAR(50) | Yes | null | Category theme |

### course_sections
Sections/topics within a course.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| course | BIGINT | No | - | FK to course.id |
| section | BIGINT | No | - | Section number (0=general) |
| name | VARCHAR(255) | Yes | null | Section name |
| summary | LONGTEXT | Yes | null | Section summary |
| summaryformat | TINYINT | No | 0 | Summary format |
| sequence | LONGTEXT | Yes | null | Comma-separated course_modules.id list (ordering) |
| visible | BIT | Yes | 1 | Section visibility |
| availability | LONGTEXT | Yes | null | Access restriction rules (JSON) |
| component | VARCHAR(100) | Yes | null | Delegate component |
| itemid | BIGINT | Yes | null | Optional delegate item ID |
| timemodified | BIGINT | No | 0 | Modification timestamp |

### course_modules
Every activity/resource instance placed in a course. Links a module type + instance to a course section.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| course | BIGINT | No | - | FK to course.id |
| module | BIGINT | No | - | FK to modules.id (activity type) |
| instance | BIGINT | No | - | FK to the activity table's id (e.g. assign.id) |
| section | BIGINT | No | - | FK to course_sections.id |
| idnumber | VARCHAR(100) | Yes | null | External ID |
| added | BIGINT | No | - | Timestamp when added |
| score | SMALLINT | No | 0 | Score value |
| indent | MEDIUMINT | No | 0 | Indentation level on course page |
| visible | BIT | Yes | 1 | Visibility to students |
| visibleoncoursepage | BIT | Yes | 1 | Show on course page (stealth mode if 0) |
| visibleold | BIT | Yes | 1 | Visibility before section hidden |
| groupmode | SMALLINT | No | 0 | Group mode override |
| groupingid | BIGINT | No | 0 | FK to groupings.id |
| completion | BIT | No | 0 | Completion tracking: 0=none, 1=manual, 2=auto |
| completiongradeitemnumber | BIGINT | Yes | null | Grade item number for auto-completion |
| completionview | BIT | No | 0 | Require view for completion |
| completionexpected | BIGINT | No | 0 | Expected completion date |
| completionpassgrade | BIT | No | 0 | Require passing grade for completion |
| showdescription | BIT | No | 0 | Show description on course page |
| availability | LONGTEXT | Yes | null | Access restriction rules (JSON) |
| deletioninprogress | BIT | No | 0 | Being deleted flag |
| downloadcontent | BIT | Yes | 1 | Allow content download |
| lang | VARCHAR(30) | Yes | null | Forced activity language |

### course_format_options
Extra settings specific to course formats (e.g. number of sections for "topics" format).

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| courseid | BIGINT | No | - | FK to course.id |
| format | VARCHAR(21) | No | - | Format plugin name |
| sectionid | BIGINT | No | 0 | FK to course_sections.id (0=course-level) |
| name | VARCHAR(100) | No | - | Option name |
| value | LONGTEXT | Yes | null | Option value |

---

## 4. ENROLLMENT TABLES

### enrol
Enrolment method instances per course. Each course can have multiple enrolment plugins (manual, self, cohort, etc.).

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| enrol | VARCHAR(20) | No | - | Plugin name (manual, self, cohort, guest, meta, etc.) |
| status | BIGINT | No | 0 | 0=active, 1=disabled (ENROL_STATUS_* constants) |
| courseid | BIGINT | No | - | FK to course.id |
| sortorder | BIGINT | No | 0 | Order of enrol plugins in course |
| name | VARCHAR(255) | Yes | null | Custom instance name |
| enrolperiod | BIGINT | Yes | 0 | Enrolment duration in seconds |
| enrolstartdate | BIGINT | Yes | 0 | Self-enrolment start date |
| enrolenddate | BIGINT | Yes | 0 | Self-enrolment end date |
| expirynotify | BIT | Yes | 0 | Pre-expiry notification |
| expirythreshold | BIGINT | Yes | 0 | Notification advance time |
| notifyall | BIT | Yes | 0 | Notify all (teacher + student) |
| password | VARCHAR(50) | Yes | null | Enrolment key/password |
| cost | VARCHAR(20) | Yes | null | Cost amount |
| currency | VARCHAR(3) | Yes | null | Currency code |
| roleid | BIGINT | Yes | 0 | Default role for enrollees |
| customint1-8 | BIGINT | Yes | null | Plugin-specific integer fields |
| customchar1-3 | VARCHAR | Yes | null | Plugin-specific char fields |
| customdec1-2 | DECIMAL(12,7) | Yes | null | Plugin-specific decimal fields |
| customtext1-4 | LONGTEXT | Yes | null | Plugin-specific text fields |
| timecreated | BIGINT | No | 0 | Creation timestamp |
| timemodified | BIGINT | No | 0 | Modification timestamp |

### user_enrolments
Links users to enrolment instances. Every enrolled user (students AND teachers) has a row here.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| status | BIGINT | No | 0 | 0=active, 1=suspended |
| enrolid | BIGINT | No | - | FK to enrol.id |
| userid | BIGINT | No | - | FK to user.id |
| timestart | BIGINT | No | 0 | Enrolment start timestamp |
| timeend | BIGINT | No | 2147483647 | Enrolment end timestamp |
| modifierid | BIGINT | No | 0 | User who enrolled/modified |
| timecreated | BIGINT | No | 0 | Creation timestamp |
| timemodified | BIGINT | No | 0 | Modification timestamp |

**Key join pattern** to get enrolled users of a course:
```sql
SELECT u.*
FROM user u
JOIN user_enrolments ue ON ue.userid = u.id
JOIN enrol e ON e.id = ue.enrolid
WHERE e.courseid = :courseid
  AND ue.status = 0
  AND e.status = 0;
```

---

## 5. GRADE TABLES

### grade_categories
Organises grade items into hierarchical categories within a course.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| courseid | BIGINT | No | - | FK to course.id |
| parent | BIGINT | Yes | null | FK to grade_categories.id (null=top) |
| depth | BIGINT | No | 0 | Nesting depth |
| path | VARCHAR(255) | Yes | null | Hierarchy path (e.g. /1/2/3) |
| fullname | VARCHAR(255) | No | - | Category name |
| aggregation | BIGINT | No | 0 | Aggregation method (0=mean, 2=median, 4=min, 6=max, 10=weighted mean, 11=simple weighted mean, 13=natural) |
| keephigh | BIGINT | No | 0 | Keep only X highest items |
| droplow | BIGINT | No | 0 | Drop X lowest items |
| aggregateonlygraded | BIT | No | 0 | Ignore empty grades |
| aggregateoutcomes | BIT | No | 0 | Include outcomes in aggregation |
| timecreated | BIGINT | No | - | Creation timestamp |
| timemodified | BIGINT | No | - | Modification timestamp |
| hidden | BIGINT | No | 0 | 0=visible, 1=hidden, >1=hidden until date |

### grade_items
One row per gradeable column in the gradebook. Activities with grades create rows here automatically.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| courseid | BIGINT | Yes | null | FK to course.id |
| categoryid | BIGINT | Yes | null | FK to grade_categories.id |
| itemname | VARCHAR(255) | Yes | null | Grade item name (pushed by module) |
| itemtype | VARCHAR(30) | No | 'mod' | Type: 'mod', 'manual', 'course', 'category' |
| itemmodule | VARCHAR(30) | Yes | null | Module name ('assign', 'quiz', 'forum', etc.) |
| iteminstance | BIGINT | Yes | null | FK to the activity table id |
| itemnumber | BIGINT | Yes | null | Distinguishes multiple grades per activity |
| iteminfo | LONGTEXT | Yes | null | Info/notes about the item |
| idnumber | VARCHAR(255) | Yes | null | External ID |
| calculation | LONGTEXT | Yes | null | Calculated grade formula (=[[gi123]]+[[gi456]]) |
| gradetype | SMALLINT | No | 1 | 0=none, 1=value, 2=scale, 3=text |
| grademax | DECIMAL(10,5) | No | 100.00000 | Maximum grade |
| grademin | DECIMAL(10,5) | No | 0.00000 | Minimum grade |
| scaleid | BIGINT | Yes | null | FK to scale.id (if gradetype=2) |
| outcomeid | BIGINT | Yes | null | FK to grade_outcomes.id |
| gradepass | DECIMAL(10,5) | No | 0.00000 | Passing grade threshold |
| multfactor | DECIMAL(10,5) | No | 1.00000 | Multiplicative factor |
| plusfactor | DECIMAL(10,5) | No | 0.00000 | Additive factor |
| aggregationcoef | DECIMAL(10,5) | No | 0.00000 | Aggregation coefficient (extra credit weight) |
| aggregationcoef2 | DECIMAL(10,5) | No | 0.00000 | Weight for natural aggregation |
| sortorder | BIGINT | No | 0 | Display sort order |
| display | BIGINT | No | 0 | Display type (real, percentage, letter, default) |
| decimals | BIT | Yes | null | Decimal places to display |
| hidden | BIGINT | No | 0 | 0=visible, 1=hidden, >1=hidden until date |
| locked | BIGINT | No | 0 | 0=unlocked, 1=locked, >1=lock after date |
| locktime | BIGINT | No | 0 | Auto-lock date |
| needsupdate | BIGINT | No | 0 | Recalculation needed flag |
| weightoverride | BIT | No | 0 | Manual weight override |
| timecreated | BIGINT | Yes | null | Creation timestamp |
| timemodified | BIGINT | Yes | null | Modification timestamp |

### grade_grades
Actual grade values. One row per user per grade_item.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| itemid | BIGINT | No | - | FK to grade_items.id |
| userid | BIGINT | No | - | FK to user.id |
| rawgrade | DECIMAL(10,5) | Yes | null | Raw grade as submitted by module |
| rawgrademax | DECIMAL(10,5) | No | 100.00000 | Max grade at time of submission |
| rawgrademin | DECIMAL(10,5) | No | 0.00000 | Min grade at time of submission |
| rawscaleid | BIGINT | Yes | null | Scale used at time of submission |
| usermodified | BIGINT | Yes | null | User who last modified the grade |
| finalgrade | DECIMAL(10,5) | Yes | null | Calculated final grade after all adjustments |
| hidden | BIGINT | No | 0 | Hidden flag/date |
| locked | BIGINT | No | 0 | Locked flag/date |
| locktime | BIGINT | No | 0 | Auto-lock date |
| exported | BIGINT | No | 0 | Last export timestamp |
| overridden | BIGINT | No | 0 | Override timestamp (0=not overridden) |
| excluded | BIGINT | No | 0 | Excluded from aggregation |
| feedback | LONGTEXT | Yes | null | Grade feedback text |
| feedbackformat | BIGINT | No | 0 | Feedback text format |
| information | LONGTEXT | Yes | null | Additional information |
| informationformat | BIGINT | No | 0 | Information text format |
| timecreated | BIGINT | Yes | null | Creation timestamp |
| timemodified | BIGINT | Yes | null | Modification timestamp |
| aggregationstatus | VARCHAR(10) | No | 'unknown' | How grade was used in aggregation |
| aggregationweight | DECIMAL(10,5) | Yes | null | Weight percentage in aggregation |

**Key join pattern** for getting grades:
```sql
SELECT gi.itemname, gg.finalgrade, gg.rawgrade
FROM grade_grades gg
JOIN grade_items gi ON gi.id = gg.itemid
WHERE gg.userid = :userid AND gi.courseid = :courseid;
```

### Additional grade tables:
- **grade_grades_history** - Audit trail of grade changes
- **grade_items_history** - Audit trail of grade item changes
- **grade_categories_history** - Audit trail of category changes
- **grade_letters** - Letter grade boundaries per context
- **grade_settings** - Per-course gradebook settings
- **grade_outcomes** - Learning outcome definitions
- **grade_outcomes_courses** - Outcomes linked to courses

---

## 6. ASSIGNMENT TABLES

### assign
Assignment activity instances.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| course | BIGINT | No | - | FK to course.id |
| name | VARCHAR(255) | No | - | Assignment name |
| intro | LONGTEXT | Yes | null | Assignment description |
| introformat | SMALLINT | No | 0 | Description format |
| alwaysshowdescription | TINYINT | No | 0 | Show description before submission opens |
| nosubmissions | TINYINT | No | 0 | No submissions (grading only) |
| submissiondrafts | TINYINT | No | 0 | Require submit button |
| sendnotifications | TINYINT | No | 0 | Notify graders on submission |
| sendlatenotifications | TINYINT | No | 0 | Notify graders on late submission |
| duedate | BIGINT | No | 0 | Due date timestamp |
| allowsubmissionsfromdate | BIGINT | No | 0 | Submissions open date |
| grade | BIGINT | No | 0 | Max grade (negative = scale ID) |
| timemodified | BIGINT | No | 0 | Modification timestamp |
| requiresubmissionstatement | TINYINT | No | 0 | Require submission statement |
| completionsubmit | TINYINT | No | 0 | Mark complete on submit |
| cutoffdate | BIGINT | No | 0 | Hard deadline (no submissions after) |
| gradingduedate | BIGINT | No | 0 | Expected grading completion date |
| teamsubmission | TINYINT | No | 0 | Group submission mode |
| requireallteammemberssubmit | TINYINT | No | 0 | All members must submit |
| teamsubmissiongroupingid | BIGINT | No | 0 | Grouping for teams |
| blindmarking | TINYINT | No | 0 | Anonymous submissions |
| hidegrader | TINYINT | No | 0 | Hide grader identity |
| revealidentities | TINYINT | No | 0 | Identities revealed flag |
| attemptreopenmethod | VARCHAR(10) | No | 'none' | none, manual, untilpass |
| maxattempts | MEDIUMINT | No | -1 | Max attempts (-1=unlimited) |
| markingworkflow | TINYINT | No | 0 | Enable marking workflow |
| markingallocation | TINYINT | No | 0 | Enable marker allocation |
| sendstudentnotifications | TINYINT | No | 1 | Default notify student on grade |
| preventsubmissionnotingroup | TINYINT | No | 0 | Require group membership |
| activity | LONGTEXT | Yes | null | Activity description |
| activityformat | SMALLINT | No | 0 | Activity text format |
| timelimit | BIGINT | No | 0 | Time limit in seconds |

### assign_submission
Student submissions for assignments.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| assignment | BIGINT | No | - | FK to assign.id |
| userid | BIGINT | No | - | FK to user.id |
| timecreated | BIGINT | No | - | Creation timestamp |
| timemodified | BIGINT | No | - | Modification timestamp |
| status | VARCHAR(10) | No | - | new, draft, submitted |
| groupid | BIGINT | No | 0 | FK to groups.id (for team submissions) |
| attemptnumber | BIGINT | No | 0 | Attempt number (0-based) |
| latest | TINYINT | No | 0 | 1=most recent attempt |

### assign_grades
Grades/feedback given to assignment submissions.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| assignment | BIGINT | No | - | FK to assign.id |
| userid | BIGINT | No | - | FK to user.id |
| timecreated | BIGINT | No | - | Creation timestamp |
| timemodified | BIGINT | No | - | Modification timestamp |
| grader | BIGINT | No | - | FK to user.id (grader) |
| grade | DECIMAL(10,5) | Yes | null | Grade value |
| attemptnumber | BIGINT | No | 0 | Attempt number |

---

## 7. QUIZ TABLES

### quiz
Quiz activity instances.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| course | BIGINT | No | - | FK to course.id |
| name | VARCHAR(255) | No | - | Quiz name |
| intro | LONGTEXT | Yes | null | Quiz introduction |
| introformat | SMALLINT | No | 0 | Intro text format |
| timeopen | BIGINT | No | 0 | Open time (0=no restriction) |
| timeclose | BIGINT | No | 0 | Close time (0=no restriction) |
| timelimit | BIGINT | No | 0 | Time limit in seconds |
| overduehandling | VARCHAR(16) | No | 'autoabandon' | autosubmit, graceperiod, autoabandon |
| graceperiod | BIGINT | No | 0 | Grace period in seconds |
| preferredbehaviour | VARCHAR(32) | No | - | Question behaviour (deferredfeedback, adaptive, etc.) |
| canredoquestions | SMALLINT | No | 0 | Allow redo within attempt |
| attempts | MEDIUMINT | No | 0 | Max attempts (0=unlimited) |
| attemptonlast | SMALLINT | No | 0 | Each attempt builds on last |
| grademethod | SMALLINT | No | 1 | 1=highest, 2=average, 3=first, 4=last |
| decimalpoints | SMALLINT | No | 2 | Decimal places for grade display |
| questiondecimalpoints | SMALLINT | No | -1 | Decimal places for question grades (-1=inherit) |
| reviewattempt | MEDIUMINT | No | 0 | Review permission bitmask |
| reviewcorrectness | MEDIUMINT | No | 0 | Review correctness bitmask |
| reviewmarks | MEDIUMINT | No | 0 | Review marks bitmask |
| reviewspecificfeedback | MEDIUMINT | No | 0 | Review specific feedback bitmask |
| reviewgeneralfeedback | MEDIUMINT | No | 0 | Review general feedback bitmask |
| reviewrightanswer | MEDIUMINT | No | 0 | Review right answer bitmask |
| reviewoverallfeedback | MEDIUMINT | No | 0 | Review overall feedback bitmask |
| questionsperpage | BIGINT | No | 0 | Questions per page (0=all on one page) |
| navmethod | VARCHAR(16) | No | 'free' | free or sequential |
| shuffleanswers | SMALLINT | No | 0 | Shuffle answer options |
| sumgrades | DECIMAL(10,5) | No | 0 | Sum of all question max marks |
| grade | DECIMAL(10,5) | No | 0 | Overall quiz max grade |
| timecreated | BIGINT | No | 0 | Creation timestamp |
| timemodified | BIGINT | No | 0 | Modification timestamp |
| password | VARCHAR(255) | No | '' | Access password |
| subnet | VARCHAR(255) | No | '' | IP restriction |
| browsersecurity | VARCHAR(32) | No | '' | Browser security setting |
| delay1 | BIGINT | No | 0 | Delay between 1st and 2nd attempt (seconds) |
| delay2 | BIGINT | No | 0 | Delay between later attempts (seconds) |
| showuserpicture | SMALLINT | No | 0 | Show user picture during attempt |
| showblocks | SMALLINT | No | 0 | Show blocks during attempt |
| completionattemptsexhausted | BIT | Yes | 0 | Complete when attempts exhausted |
| completionminattempts | BIGINT | No | 0 | Min attempts for completion |
| allowofflineattempts | BIT | Yes | 0 | Allow offline attempts (mobile) |

### quiz_attempts
Records of each user's attempt at a quiz.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| quiz | BIGINT | No | - | FK to quiz.id |
| userid | BIGINT | No | - | FK to user.id |
| attempt | MEDIUMINT | No | - | Attempt number (1-based) |
| uniqueid | BIGINT | No | - | FK to question_usages.id |
| layout | LONGTEXT | Yes | null | Question order for this attempt |
| currentpage | BIGINT | No | 0 | Current page number |
| preview | SMALLINT | No | 0 | Preview attempt flag |
| state | VARCHAR(16) | No | - | inprogress, overdue, finished, abandoned |
| timestart | BIGINT | No | 0 | Attempt start time |
| timefinish | BIGINT | No | 0 | Attempt finish time |
| timemodified | BIGINT | No | - | Last modification time |
| timemodifiedoffline | BIGINT | No | 0 | Last offline modification time |
| timecheckstate | BIGINT | Yes | 0 | When state was last checked |
| sumgrades | DECIMAL(10,5) | Yes | null | Total marks achieved |
| gradednotificationsenttime | BIGINT | Yes | null | Notification sent timestamp |

### quiz_slots
Links questions to quiz positions.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| slot | BIGINT | No | - | Slot/position number |
| quizid | BIGINT | No | - | FK to quiz.id |
| page | BIGINT | No | - | Page number |
| requireprevious | SMALLINT | No | 0 | Must complete previous question |
| maxmark | DECIMAL(12,7) | No | 0 | Maximum mark for this slot |

### quiz_grades
Stores the overall grade for each user's quiz (after grademethod applied).

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| quiz | BIGINT | No | - | FK to quiz.id |
| userid | BIGINT | No | - | FK to user.id |
| grade | DECIMAL(10,5) | No | 0 | Calculated grade |
| timemodified | BIGINT | No | - | Last recalculation time |

### Question Engine Tables (shared across quiz, lesson, etc.)
- **question** - Question definitions (id, category, parent, name, questiontext, qtype, generalfeedback, etc.)
- **question_categories** - Question bank categories
- **question_usages** - A usage context for questions (one per quiz attempt)
- **question_attempts** - Per-question attempt data within a usage
- **question_attempt_steps** - State transitions within a question attempt
- **question_attempt_step_data** - Key-value data for each step

---

## 8. FORUM / MESSAGING TABLES

### forum
Forum activity instances.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| course | BIGINT | No | - | FK to course.id |
| type | VARCHAR(20) | No | 'general' | Forum type: general, single, news, social, eachuser, qanda, blog |
| name | VARCHAR(1333) | No | - | Forum name |
| intro | LONGTEXT | Yes | null | Forum description |
| introformat | SMALLINT | No | 0 | Description format |
| duedate | BIGINT | No | 0 | Due date (calendar only, not grading) |
| cutoffdate | BIGINT | No | 0 | No posts accepted after this date |
| assessed | BIGINT | No | 0 | Rating aggregate type |
| assesstimestart | BIGINT | No | 0 | Rating period start |
| assesstimefinish | BIGINT | No | 0 | Rating period end |
| scale | BIGINT | No | 0 | Grading scale |
| grade_forum | BIGINT | No | 0 | Whole-forum grade value |
| maxbytes | BIGINT | No | 0 | Max attachment size |
| maxattachments | BIGINT | Yes | 1 | Max attachments per post |
| forcesubscribe | BIT | No | 0 | Force subscription |
| trackingtype | TINYINT | No | 1 | Read tracking mode |
| rsstype | TINYINT | No | 0 | RSS feed type |
| rssarticles | TINYINT | No | 0 | RSS article count |
| timemodified | BIGINT | No | 0 | Modification timestamp |
| warnafter | BIGINT | No | 0 | Warning post threshold |
| blockafter | BIGINT | No | 0 | Blocking post threshold |
| blockperiod | BIGINT | No | 0 | Blocking period in seconds |
| completiondiscussions | INT | No | 0 | Discussions required for completion |
| completionreplies | INT | No | 0 | Replies required for completion |
| completionposts | INT | No | 0 | Total posts required for completion |
| displaywordcount | BIT | No | 0 | Show word count |
| lockdiscussionafter | BIGINT | No | 0 | Lock discussion after this period |

### forum_discussions
Discussion threads within forums.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| course | BIGINT | No | - | FK to course.id |
| forum | BIGINT | No | - | FK to forum.id |
| name | VARCHAR(255) | No | - | Discussion subject/title |
| firstpost | BIGINT | No | - | FK to forum_posts.id (opening post) |
| userid | BIGINT | No | - | Creator user ID |
| groupid | BIGINT | No | -1 | FK to groups.id (-1=all) |
| assessed | BIT | Yes | 1 | Assessment enabled |
| timemodified | BIGINT | No | - | Last activity timestamp |
| usermodified | BIGINT | No | - | User who last posted |
| timestart | BIGINT | No | 0 | Display start date |
| timeend | BIGINT | No | 0 | Display end date |
| pinned | BIT | No | 0 | Pinned to top |
| timelocked | BIGINT | No | 0 | Lock timestamp |

### forum_posts
Individual posts within discussions. Hierarchical (parent-child for replies).

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| discussion | BIGINT | No | - | FK to forum_discussions.id |
| parent | BIGINT | No | 0 | FK to forum_posts.id (0=root post) |
| userid | BIGINT | No | - | Post author |
| created | BIGINT | No | - | Creation timestamp |
| modified | BIGINT | No | - | Modification timestamp |
| mailed | TINYINT | No | 0 | Email sent flag |
| subject | VARCHAR(255) | No | - | Post subject |
| message | LONGTEXT | Yes | null | Post body HTML |
| messageformat | TINYINT | No | 0 | Message format |
| messagetrust | TINYINT | No | 0 | Trusted content flag |
| attachment | VARCHAR(100) | No | '' | Attachment indicator |
| totalscore | SMALLINT | No | 0 | Total rating score |
| mailnow | BIGINT | No | 0 | Send immediately flag |
| deleted | BIT | No | 0 | Soft-deleted |
| privatereplyto | BIGINT | No | 0 | Private reply to user |
| wordcount | BIGINT | Yes | null | Word count |
| charcount | BIGINT | Yes | null | Character count |

### Additional forum tables:
- **forum_subscriptions** - User forum subscriptions (id, userid, forum)
- **forum_discussion_subs** - Per-discussion subscription overrides
- **forum_read** - Read tracking records (id, userid, forumid, discussionid, postid, firstread, lastread)
- **forum_track_prefs** - User tracking preferences
- **forum_digests** - Digest mail preferences
- **forum_grades** - Whole-forum grades
- **forum_queue** - Posts queued for mailing

### messages
Core messaging table (Moodle 3.5+).

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| useridfrom | BIGINT | No | - | FK to user.id (sender) |
| conversationid | BIGINT | No | - | FK to message_conversations.id |
| subject | LONGTEXT | Yes | null | Message subject |
| fullmessage | LONGTEXT | Yes | null | Plain text message |
| fullmessageformat | BIT | No | 0 | Message format |
| fullmessagehtml | LONGTEXT | Yes | null | HTML message |
| smallmessage | LONGTEXT | Yes | null | Short/summary message |
| timecreated | BIGINT | No | - | Creation timestamp |
| fullmessagetrust | TINYINT | No | 0 | Trusted content flag |
| customdata | LONGTEXT | Yes | null | JSON-serialised custom data for processors |

### Related messaging tables:
- **message_conversations** - Conversation records (id, type, name, convhash, enabled, timecreated, timemodified)
- **message_conversation_members** - Users in conversations (id, conversationid, userid, timecreated)
- **message_user_actions** - Read/delete actions on messages (id, userid, messageid, action, timecreated)
- **message_contacts** - User contact list
- **message_contact_requests** - Pending contact requests
- **message_users_blocked** - Blocked users
- **notifications** - System notifications (id, useridfrom, useridto, subject, fullmessage, timecreated, timeread, etc.)

---

## 9. FILE / RESOURCE TABLES

### files
Central file storage table. All files in Moodle go through the File API and are stored here.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| contenthash | VARCHAR(40) | No | - | SHA1 hash of file content (deduplication key) |
| pathnamehash | VARCHAR(40) | No | - | SHA1 of full virtual path (unique) |
| contextid | BIGINT | No | - | FK to context.id (owner context) |
| component | VARCHAR(100) | No | - | Frankenstyle component (mod_assign, course, user, etc.) |
| filearea | VARCHAR(50) | No | - | Area within component (intro, submission, content, draft, etc.) |
| itemid | BIGINT | No | - | Plugin-specific item ID |
| filepath | VARCHAR(255) | No | - | Virtual directory path (always starts/ends with /) |
| filename | VARCHAR(255) | No | - | Filename (. for directories) |
| userid | BIGINT | Yes | null | Uploading user ID |
| filesize | BIGINT | No | - | Size in bytes |
| mimetype | VARCHAR(100) | Yes | null | MIME type |
| status | BIGINT | No | 0 | Status (0=normal) |
| source | LONGTEXT | Yes | null | Original source info |
| author | VARCHAR(255) | Yes | null | Original author |
| license | VARCHAR(255) | Yes | null | License identifier |
| timecreated | BIGINT | No | - | Creation timestamp |
| timemodified | BIGINT | No | - | Modification timestamp |
| sortorder | BIGINT | No | 0 | Sort order |
| referencefileid | BIGINT | Yes | null | FK to files_reference.id (repository aliases) |

> **Note:** Actual file content is stored on disk in `$CFG->dataroot/filedir/` organized by contenthash. The database stores metadata only.

### resource
"File" resource activity instances (mod_resource).

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| course | BIGINT | No | - | FK to course.id |
| name | VARCHAR(255) | No | - | Resource name |
| intro | LONGTEXT | Yes | null | Description |
| introformat | SMALLINT | No | 0 | Description format |
| tobemigrated | SMALLINT | No | 0 | Migration flag |
| legacyfiles | SMALLINT | No | 0 | Legacy files mode |
| legacyfileslast | BIGINT | Yes | null | Last legacy migration |
| display | SMALLINT | No | 0 | Display method |
| displayoptions | LONGTEXT | Yes | null | Display options (JSON) |
| filterfiles | SMALLINT | No | 0 | Filter file content |
| revision | BIGINT | No | 0 | Content revision counter |
| timemodified | BIGINT | No | 0 | Modification timestamp |

### Additional content tables:
- **url** - URL resource instances
- **page** - Page resource instances
- **book** - Book activity instances
- **book_chapters** - Book chapters
- **folder** - Folder resource instances
- **label** - Label (text/media on course page) instances
- **files_reference** - External repository file references

---

## 10. LOG / EVENT TABLES

### logstore_standard_log
Primary event log table (Moodle 2.7+ standard log store). Stores ALL events.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| eventname | VARCHAR(255) | No | - | Fully qualified event class (e.g. \core\event\course_viewed) |
| component | VARCHAR(100) | No | - | Component (core, mod_assign, etc.) |
| action | VARCHAR(100) | No | - | Action (viewed, created, updated, deleted, etc.) |
| target | VARCHAR(100) | No | - | Target entity (course, user, attempt, etc.) |
| objecttable | VARCHAR(50) | Yes | null | Database table of the object |
| objectid | BIGINT | Yes | null | ID in the object table |
| crud | VARCHAR(1) | No | - | c=create, r=read, u=update, d=delete |
| edulevel | BIT | No | - | 0=other, 1=teaching, 2=participating |
| contextid | BIGINT | No | - | FK to context.id |
| contextlevel | BIGINT | No | - | Context level (10,30,40,50,70,80) |
| contextinstanceid | BIGINT | No | - | Context instance ID |
| userid | BIGINT | No | - | Acting user |
| courseid | BIGINT | Yes | null | Course context (null if not course-related) |
| relateduserid | BIGINT | Yes | null | Affected user (if different from actor) |
| anonymous | BIT | Yes | 0 | Anonymous event flag |
| other | LONGTEXT | Yes | null | Serialised extra data |
| timecreated | BIGINT | No | - | Event Unix timestamp |
| origin | VARCHAR(10) | Yes | null | cli, cron, ws, web, restore |
| ip | VARCHAR(45) | Yes | null | IP address (IPv4 or IPv6) |
| realuserid | BIGINT | Yes | null | Real user when using "login as" |

### log (legacy)
Legacy log table (pre-2.7). Deprecated but may still exist.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| time | BIGINT | No | - | Event timestamp |
| userid | BIGINT | No | - | Acting user |
| ip | VARCHAR(45) | No | - | IP address |
| course | BIGINT | No | - | Course ID |
| module | VARCHAR(20) | No | - | Module name |
| cmid | BIGINT | No | - | Course module ID |
| action | VARCHAR(40) | No | - | Action name |
| url | VARCHAR(100) | No | - | Relative URL |
| info | VARCHAR(255) | No | - | Extra info |

### Additional logging/stats tables:
- **task_log** - Scheduled/adhoc task execution logs
- **upgrade_log** - Plugin upgrade history
- **config_log** - Configuration change audit trail
- **stats_daily / stats_weekly / stats_monthly** - Aggregated site statistics
- **stats_user_daily / stats_user_weekly / stats_user_monthly** - Per-user statistics

---

## 11. COMPLETION TRACKING TABLES

### course_completions
Tracks overall course completion per user.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| userid | BIGINT | No | - | FK to user.id |
| course | BIGINT | No | - | FK to course.id |
| timeenrolled | BIGINT | No | - | Enrolment timestamp |
| timestarted | BIGINT | No | - | First access to course |
| timecompleted | BIGINT | Yes | null | Completion timestamp (null=not complete) |
| reaggregate | BIGINT | No | 0 | Reaggregation needed flag |

### course_completion_criteria
Defines what criteria must be met for course completion.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| course | BIGINT | No | - | FK to course.id |
| criteriatype | BIGINT | No | - | Type: 1=activity, 2=course grade, 3=role, 4=self, 5=date, 6=duration, 7=unenrol, 8=course completion, 9=competency |
| module | VARCHAR(100) | Yes | null | Module type (if activity criteria) |
| moduleinstance | BIGINT | Yes | null | FK to course_modules.id |
| courseinstance | BIGINT | Yes | null | FK to course.id (if prerequisite course) |
| enrolperiod | BIGINT | Yes | null | Duration in days after enrolment |
| timeend | BIGINT | Yes | null | Deadline timestamp |
| gradepass | DECIMAL(10,5) | Yes | null | Minimum passing grade |
| role | BIGINT | Yes | null | FK to role.id (for manual completion by role) |

### course_completion_crit_compl
Records which criteria each user has satisfied.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| userid | BIGINT | No | - | FK to user.id |
| course | BIGINT | No | - | FK to course.id |
| criteriaid | BIGINT | No | - | FK to course_completion_criteria.id |
| gradefinal | DECIMAL(10,5) | Yes | null | Final grade (for grade criteria) |
| unenroled | BIGINT | Yes | null | Unenrolment timestamp |
| timecompleted | BIGINT | Yes | null | When criterion was met |

### course_completion_aggr_methd
Defines how completion criteria are aggregated (all required vs. any).

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| course | BIGINT | No | - | FK to course.id |
| criteriatype | BIGINT | Yes | null | Criteria type (null=overall) |
| method | TINYINT | No | - | 1=all, 2=any |
| value | DECIMAL(10,5) | Yes | null | Threshold value |

### course_modules_completion
Per-activity completion tracking for each user.

| Column | Type | Nullable | Default | Description |
|--------|------|----------|---------|-------------|
| id | BIGINT | No | auto | Primary key |
| coursemoduleid | BIGINT | No | - | FK to course_modules.id |
| userid | BIGINT | No | - | FK to user.id |
| completionstate | BIT | No | - | 0=incomplete, 1=complete, 2=complete-pass, 3=complete-fail |
| viewed | BIT | Yes | null | null=not tracked, 0=not viewed, 1=viewed |
| overrideby | BIGINT | Yes | null | User who manually overrode the state |
| timemodified | BIGINT | No | - | Last state change timestamp |

---

## 12. OTHER IMPORTANT TABLES

### Groups
- **groups** - Group definitions (id, courseid, name, idnumber, description, timecreated, timemodified)
- **groups_members** - Group membership (id, groupid, userid, timeadded, component, itemid)
- **groupings** - Grouping definitions (id, courseid, name, idnumber, description, timecreated, timemodified)
- **groupings_groups** - Groups within groupings (id, groupingid, groupid, timeadded)

### Cohorts
- **cohort** - Site/category-wide cohort definitions (id, contextid, name, idnumber, description, visible, component, timecreated, timemodified)
- **cohort_members** - Cohort membership (id, cohortid, userid, timeadded)

### Tags
- **tag** - Tag definitions (id, userid, name, rawname, tagcollid, timemodified)
- **tag_instance** - Tag-to-item links (id, tagid, component, itemtype, itemid, contextid, tiuserid, ordering, timecreated, timemodified)

### Badges
- **badge** - Badge definitions (id, name, description, image, timecreated, timemodified, usercreated, usermodified, issuername, courseid, type, etc.)
- **badge_issued** - Awarded badges (id, badgeid, userid, uniquehash, dateissued, dateexpire)
- **badge_criteria** - Badge earning criteria

### Competencies
- **competency** - Competency definitions
- **competency_framework** - Competency frameworks
- **competency_coursecomp** - Competencies linked to courses
- **competency_usercomp** - User competency ratings
- **competency_plan** - Learning plans

### Calendar
- **event** - Calendar events (id, name, description, courseid, groupid, userid, modulename, instance, eventtype, timestart, timeduration, timesort, visible, timemodified)
- **event_subscriptions** - iCal subscriptions

### SCORM
- **scorm** - SCORM package instances
- **scorm_scoes** - SCO (Shareable Content Object) definitions
- **scorm_scoes_track** - SCO tracking data (element, value per user per SCO)

### Sessions
- **sessions** - User session storage (id, state, sid, userid, sessdata, timecreated, timemodified, firstip, lastip)

---

## KEY RELATIONSHIP PATTERNS

### Getting enrolled users with roles in a course:
```sql
SELECT u.id, u.firstname, u.lastname, u.email, r.shortname AS rolename
FROM user u
JOIN user_enrolments ue ON ue.userid = u.id
JOIN enrol e ON e.id = ue.enrolid
JOIN role_assignments ra ON ra.userid = u.id
JOIN context ctx ON ctx.id = ra.contextid
JOIN role r ON r.id = ra.roleid
WHERE e.courseid = :courseid
  AND ctx.contextlevel = 50
  AND ctx.instanceid = :courseid
  AND ue.status = 0
  AND e.status = 0
  AND u.deleted = 0;
```

### Getting all grades for a course:
```sql
SELECT u.firstname, u.lastname, gi.itemname, gg.finalgrade, gi.grademax
FROM grade_grades gg
JOIN grade_items gi ON gi.id = gg.itemid
JOIN user u ON u.id = gg.userid
WHERE gi.courseid = :courseid
  AND gi.itemtype = 'mod'
ORDER BY u.lastname, gi.sortorder;
```

### Getting course completion status:
```sql
SELECT u.firstname, u.lastname, cc.timecompleted,
       CASE WHEN cc.timecompleted IS NOT NULL THEN 'Complete' ELSE 'Incomplete' END AS status
FROM course_completions cc
JOIN user u ON u.id = cc.userid
WHERE cc.course = :courseid;
```

---

## REFERENCES

- [Database Schema Introduction - MoodleDocs](https://docs.moodle.org/dev/Database_schema_introduction)
- [Database Schema - Moodle Developer Resources](https://docs.moodle.org/dev/Database_Schema)
- [XMLDB Documentation - MoodleDocs](https://docs.moodle.org/dev/XMLDB_Documentation)
- [Moodle ERD (examulator.com) - Moodle 5.1](https://www.examulator.com/er/output/index.html)
- [Moodle LMS 3.9 Database Schema - Zoola Analytics](https://moodleschema.zoola.io/)
- [Grades - MoodleDocs](https://docs.moodle.org/dev/Grades)
- [Quiz Database Structure - MoodleDocs](https://docs.moodle.org/dev/Quiz_database_structure)
- [Question Database Structure - MoodleDocs](https://docs.moodle.org/dev/Question_database_structure)
- [Logging 2 - MoodleDocs](https://docs.moodle.org/dev/Logging_2)
