---
title: Help Center
navigation:
  - section: Help Center
  - document: overview_doc
    label: Overview
  - document: data_sources_doc
    label: Data Sources
  - document: data_definitions_doc
    label: Data Definitions
  - document: faq_doc
    label: FAQ
  - document: release_notes_doc
    label: Release Notes
---

## Dimensions and Measures

### Dimension: Created At
- **Type:** Time
- **Timeframes:** Raw, Time, Hour, Hour of Day, Date, Day of Week, Week, Month, Quarter, Year
- **SQL:** `${TABLE}."CREATED_AT"`
- **Description:** This dimension represents the timestamp when an issue was created. It provides information about the exact date and time an issue was initially reported or registered within the system. The dimension offers various timeframes for analysis, from raw timestamp to higher-level time units like hour, day, week, month, quarter, and year. This information is valuable for understanding the distribution of issue creation over different time intervals and identifying any patterns or trends in issue creation over time.

### Dimension Group: sla_start_timer
- **Type:** Time
- **Label:** SLA Started At
- **Timeframes:** Raw, Time, Hour, Hour of Day, Date, Week, Month, Quarter, Year
- **SQL:** `${TABLE}."SLA_STARTING_TIMER"`
- **Description:** Considers latest Creation/Reopening Date to start timing SLA Calculation

### Dimension: sla_start_timer_category
- **Type:** String
- **Label:** SLA Started at Category
- **SQL:** `${TABLE}."SLA_STARTING_TIMER_CATEGORY"`
- **Description:** SLA Start Date for the last 30 days or 30 days +

### Dimension Group: first_response_time
- **Type:** Time
- **Label:** First Response at
- **Timeframes:** Raw, Time, Date, Week, Month, Quarter, Year
- **SQL:** `${TABLE}."FIRST_RESPONSE_TIME"`
- **Description:** First Response in Ticket used for FRT SLA Calculation

### Dimension Group: first_assigned
- **Type:** Time
- **Label:** First Assigned at
- **Timeframes:** Raw, Time, Date, Week, Month, Quarter, Year
- **SQL:** `${TABLE}."FIRST_ASSIGNED_AT"`
- **Description:** Issue First Time Assigned Timestamp

### Dimension Group: resolution_day
- **Type:** Time
- **Label:** Resolved at
- **Timeframes:** Raw, Time, Date, Week, Month, Quarter, Year
- **SQL:** `${TABLE}."RESOLVED_AT"`
- **Description:** Issue Resolution Timestamp

### Dimension Group: due_date
- **Type:** Time
- **Label:** Due Date at
- **Timeframes:** Raw, Time, Date, Week, Month, Quarter, Year
- **SQL:** `${TABLE}."DUE_DATE"`
- **Description:** Issue Due Date Timestamp

### Dimension: id
- **Type:** Number
- **Primary Key:** Yes
- **SQL:** `${TABLE}."ISSUE_ID"`
- **Description:** JIRA Issue Identifier

### Dimension: issue_project_key
- **Type:** String
- **Label:** Project Key
- **SQL:** `${TABLE}."PROJECT_KEY"`
- **Description:** JIRA Project Key Identifier

### Dimension: issue_key
- **Type:** String
- **Label:** Issue Key
- **SQL:** `${TABLE}."ISSUE_KEY"`
- **Description:** Issue Key Identifier in Jira

### Dimension: fincrime_type_of_review_requested
- **Type:** String
- **Label:** Fincrime Type of Review Requested
- **SQL:** `${TABLE}."FINCRIME_TYPE_OF_REVIEW_REQUESTED"`
- **Description:** Categorical field indicating the type of fincrime review requested on a ticket

### Dimension: fincrime_type_of_fraud_incident
- **Type:** String
- **Label:** Fincrime Type of Fraud Incident
- **SQL:** `${TABLE}."FINCRIME_TYPE_OF_FRAUD_INCIDENT"`
- **Description:** Categorical field indicating the type of fincrime fraud incident on a ticket

### Dimension: fincrime_accounts_count
- **Type:** Number
- **Label:** Fincrime Account Count
- **SQL:** `${TABLE}."FINCRIME_ACCOUNTS_COUNT"`
- **Description:** Numerical field indicating the number of accounts being reviewed in the ticket

### Dimension: team_name
- **Type:** String
- **Label:** Team Name
- **SQL:** `${TABLE}."PROJECT_NAME"`
- **Description:** Indicates Team/Project Name

### Dimension: priority
- **Type:** String
- **Label:** Priority
- **SQL:** `${TABLE}."PRIORITY"`
- **Description:** Urgent, high, medium, low, or no priority
- **Group Label:** Priority dimensions

### Dimension: priority_order
- **Type:** String
- **Label:** Priority Order
- **SQL:** `${TABLE}."PRIORITY_ORDER"`
- **Description:** 1) Urgent, 2) High, 3) Medium, 4) Low, 5) No priority
- **Group Label:** Priority dimensions

### Dimension: project_category
- **Type:** String
- **Label:** Priority Category
- **SQL:** `${TABLE}."PROJECT_CATEGORY"`
- **Description:** If project is related to the product

### Dimension: status_category
- **Type:** String
- **Label:** Status Category
- **SQL:** `${TABLE}."STATUS_CATEGORY"`
- **Description:** To Do, In Progress, Done

### Dimension: epic_name
- **Type:** String
- **Label:** Epic Name
- **SQL:** `${TABLE}."EPIC_NAME"`
- **Description:** Epic Issue name

### Dimension: epic_key
- **Type:** String
- **Label:** Epic Key
- **SQL:** `${TABLE}."EPIC_KEY"`
- **Description:** Epic key

### Dimension: top_epic_name
- **Type:** String
- **Label:** Top Epic Name
- **SQL:** `${TABLE}."TOP_EPIC_NAME"`
- **Description:** Top epic name

### Dimension: top_epic_key
- **Type:** String
- **Label:** Top Epic Key
- **SQL:** `${TABLE}."TOP_EPIC_KEY"`
- **Description:** Top epic key
