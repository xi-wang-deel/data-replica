# stg_jira_deel__board

{% docs jira_deel_board__id %}
Is the Database Unique Identifier for each JIRA Board.
{% enddocs %}

{% docs jira_deel_board__name %}
Is the Display Name assigned to each JIRA Board by the Creator
{% enddocs %}

{% docs jira_deel_board__type %}
Is the type or style of the board. Can be either scrum, simple or kanban.
{% enddocs %}

{% docs jira_deel_board___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}

{% docs jira_deel_board___fivetran_deleted %}
Fivetran deleted timestamp.
{% enddocs %}




# stg_jira_deel__comment

{% docs jira_deel_comment__id %}
The ID of the comment.
{% enddocs %}

{% docs jira_deel_comment__issue_id %}
The ID or key of the issue.
{% enddocs %}

{% docs jira_deel_comment__author_id %}
The ID of the user who created the comment.
{% enddocs %}

{% docs jira_deel_comment__update_author_id %}
The ID of the user who updated the comment last.
{% enddocs %}

{% docs jira_deel_comment__body %}
The comment text.
{% enddocs %}

{% docs jira_deel_comment__created %}
The date and time at which the comment was created.
{% enddocs %}

{% docs jira_deel_comment__updated %}
The date and time at which the comment was updated last.
{% enddocs %}

{% docs jira_deel_comment__is_public %}
Whether the comment is visible in Jira Service Desk. Defaults to true when comments are created in the Jira Cloud Platform.
{% enddocs %}

{% docs jira_deel_comment___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}





# stg_jira_deel__epic

{% docs jira_deel_epic__id %}
The ID of the issue that is used as epic.
{% enddocs %}

{% docs jira_deel_epic__key %}
The key of the issue that is used as epic.
{% enddocs %}

{% docs jira_deel_epic__name %}
The name of the epic defined in JIRA.
{% enddocs %}

{% docs jira_deel_epic__summary %}
The summary of the epic.
{% enddocs %}

{% docs jira_deel_epic__done %}
True if epic is marked as done.
{% enddocs %}

{% docs jira_deel_epic___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}






# stg_jira_deel__field

{% docs jira_deel_field__id %}
The ID of the field.
{% enddocs %}

{% docs jira_deel_field__name %}
The name of the field.
{% enddocs %}

{% docs jira_deel_field__is_custom %}
Whether the field is a custom field.
{% enddocs %}

{% docs jira_deel_field__is_array %}
True if field is of type array
{% enddocs %}

{% docs jira_deel_field___fivetran_deleted %}
Fivetran deleted timestamp.
{% enddocs %}

{% docs jira_deel_field___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}




# stg_jira_deel__field_option

{% docs jira_deel_field_option__id %}
The ID of the custom field option.
{% enddocs %}

{% docs jira_deel_field_option__parent_id %}
Fields' option parent id.
{% enddocs %}

{% docs jira_deel_field_option__name %}
Display name for the field option.
{% enddocs %}

{% docs jira_deel_field_option___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}





# stg_jira_deel__issue_board

{% docs jira_deel_issue_board__board_id %}
Board unique identifier.
{% enddocs %}

{% docs jira_deel_issue_board__issue_id %}
Issue to Board mapping.
{% enddocs %}

{% docs jira_deel_issue_board___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}

{% docs jira_deel_issue_board___fivetran_deleted %}
Fivetran deleted timestamp.
{% enddocs %}






# stg_jira_deel__issue

{% docs jira_deel_issue__id %}
Is the Database Unique Identifier for each JIRA Issue.
{% enddocs %}

{% docs jira_deel_issue__key %}
Issue key as display name inside JIRA UI.
{% enddocs %}

{% docs jira_deel_issue__parent_id %}
Parent ID for child issues.
{% enddocs %}

{% docs jira_deel_issue__resolution %}
Resolution type when closing the issue.
{% enddocs %}

{% docs jira_deel_issue__last_viewed %}
Timestamp with last user view in JIRA UI.
{% enddocs %}

{% docs jira_deel_issue___original_estimate %}
Time originally estimated to handle issue.
{% enddocs %}

{% docs jira_deel_issue__assignee %}
ID of the user assigned to the issue.
{% enddocs %}

{% docs jira_deel_issue__reporter %}
ID of the user marked as reporter to the issue.
{% enddocs %}

{% docs jira_deel_issue__issue_type %}
Issue type assigned to the issue. Issue Types are defined in each project (i.e: Task, Epic, Story, Bug, Others.)
{% enddocs %}

{% docs jira_deel_issue__project %}
Project ID linked to the issue.
{% enddocs %}

{% docs jira_deel_issue__resolved %}
Timestamp for resolution time.
{% enddocs %}

{% docs jira_deel_issue__updated %}
Timestamp for update time.
{% enddocs %}

{% docs jira_deel_issue__original_estimate %}
Issue time estimation to close it.
{% enddocs %}

{% docs jira_deel_issue__description %}
Issue summary describing the problem.
{% enddocs %}

{% docs jira_deel_issue__summary %}
Issue summary description.
{% enddocs %}

{% docs jira_deel_issue__environment %}
Environment where the technical issue occurred.
{% enddocs %}

{% docs jira_deel_issue__due_date %}
Timestamp for issue due date.
{% enddocs %}

{% docs jira_deel_issue__status_category_changed %}
Timestamp for last status category change.
{% enddocs %}

{% docs jira_deel_issue__priority %}
Issue priority type. It can be Urgent, high, medium, low or no priority
{% enddocs %}

{% docs jira_deel_issue__remaining_estimate %}
Remaining Time  left from the originally estimated to handle the issue.
{% enddocs %}

{% docs jira_deel_issue__status %}
Issue current status type.
{% enddocs %}

{% docs jira_deel_issue__creator %}
ID of the user who created the issue.
{% enddocs %}

{% docs jira_deel_issue__time_spent %}
Time Spent to handle the issue.
{% enddocs %}

{% docs jira_deel_issue__work_ratio %}
Work Ratio defined in the issue.
{% enddocs %}

{% docs jira_deel_issue__created %}
This dimension represents the timestamp when an issue was created. It provides information about the exact date and time an issue was initially reported or registered within the system. The dimension offers various timeframes for analysis, from raw timestamp to higher-level time units like hour, day, week, month, quarter, and year. This information is valuable for understanding the distribution of issue creation over different time intervals and identifying any patterns or trends over time.
{% enddocs %}

{% docs jira_deel_issue__security_level %}
Security level field
{% enddocs %}

{% docs jira_deel_issue___fivetran_deleted %}
Fivetran deleted timestamp.
{% enddocs %}

{% docs jira_deel_issue___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}







# stg_jira_deel__issue_field_history

{% docs jira_deel_issue_field_history__field_id %}
Field unique identifier
{% enddocs %}

{% docs jira_deel_issue_field_history__issue_id %}
The ID of the issue.
{% enddocs %}

{% docs jira_deel_issue_field_history__field_updated_at %}
The time at which the change took place.
{% enddocs %}

{% docs jira_deel_issue_field_history__value %}
Value key assigned to the field.
{% enddocs %}

{% docs jira_deel_issue_field_history__is_active %}
True if field is still active in the issue.
{% enddocs %}

{% docs jira_deel_issue_field_history__author_id %}
The user who made the change.
{% enddocs %}

{% docs jira_deel_issue_field_history___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}







# stg_jira_deel__issue_link

{% docs jira_deel_issue_link__issue_id %}
The ID of the issue.
{% enddocs %}

{% docs jira_deel_issue_link__related_issue_id %}
ID of the Issue that's related to the primary Issue
{% enddocs %}

{% docs jira_deel_issue_link__relationship %}
Relationship between the primary issue and the related issue.
{% enddocs %}

{% docs jira_deel_issue_link___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}






# stg_jira_deel__issue_multiselect_history

{% docs jira_deel_issue_multiselect_history__field_id %}
Field unique identifier
{% enddocs %}

{% docs jira_deel_issue_multiselect_history__issue_id %}
The ID of the issue.
{% enddocs %}

{% docs jira_deel_issue_multiselect_history__time %}
The time at which the change took place.
{% enddocs %}

{% docs jira_deel_issue_multiselect_history___fivetran_id %}
Fivetran multiselect ID.
{% enddocs %}

{% docs jira_deel_issue_multiselect_history__value %}
Value key inserted to the multiselect field.
{% enddocs %}

{% docs jira_deel_issue_multiselect_history__is_active %}
True if field and value is still active in the issue.
{% enddocs %}

{% docs jira_deel_issue_multiselect_history__author_id %}
The user who made the change.
{% enddocs %}

{% docs jira_deel_issue_multiselect_history___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}





# stg_jira_deel__issue_type

{% docs jira_deel_issue_type__id %}
The ID of the issue type.
{% enddocs %}

{% docs jira_deel_issue_type__name %}
The name of the issue type.
{% enddocs %}

{% docs jira_deel_issue_type__description %}
The description of the issue type.
{% enddocs %}

{% docs jira_deel_issue_type__subtask %}
Whether this issue type is used to create subtasks.
{% enddocs %}

{% docs jira_deel_issue_type___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}





# stg_jira_deel__priority

{% docs jira_deel_priority__id %}
The ID of the issue priority.
{% enddocs %}

{% docs jira_deel_priority__name %}
The name of the issue priority.
{% enddocs %}

{% docs jira_deel_priority__priority_order %}
Custom Numerical Order given to issue priority. 1) Urgent, 2) High, 3) Medium, 4) Low, 5) No priority
{% enddocs %}

{% docs jira_deel_priority__description %}
The description of the issue priority.
{% enddocs %}

{% docs jira_deel_priority___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}




# stg_jira_deel__project_category

{% docs jira_deel_project_category__id %}
The ID of the project category.
{% enddocs %}

{% docs jira_deel_project_category__name %}
The name of the project category. Required on create, optional on update.
{% enddocs %}

{% docs jira_deel_project_category__description %}
The description of the project category.
{% enddocs %}

{% docs jira_deel_project_category___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}





# stg_jira_deel__project

{% docs jira_deel_project__id %}
The ID of the project.
{% enddocs %}

{% docs jira_deel_project__key %}
The key of the project.
{% enddocs %}

{% docs jira_deel_project__name %}
The name of the project.
{% enddocs %}

{% docs jira_deel_project__project_type_key %}
The project type of the project.
{% enddocs %}

{% docs jira_deel_project__description %}
A brief description of the project.
{% enddocs %}

{% docs jira_deel_project__project_category_id %}
The category ID the project belongs to.
{% enddocs %}

{% docs jira_deel_project__lead_id %}
The ID of the project lead.
{% enddocs %}

{% docs jira_deel_project__permission_scheme_id %}
User permissions on the project.
{% enddocs %}

{% docs jira_deel_project___fivetran_deleted %}
Fivetran deleted timestamp.
{% enddocs %}

{% docs jira_deel_project___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}





# stg_jira_deel__request

{% docs jira_deel_request__issue_id %}
The ID of the issue.
{% enddocs %}

{% docs jira_deel_request__request_type_id %}
The ID of the request type.
{% enddocs %}

{% docs jira_deel_request__service_desk_id %}
The ID of the service desk linked to the request type.
{% enddocs %}

{% docs jira_deel_request__link %}
The issue link.
{% enddocs %}

{% docs jira_deel_request__fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}








# stg_jira_deel__request_type

{% docs jira_deel_request_type__request_id %}
The ID of the request type.
{% enddocs %}

{% docs jira_deel_request_type__service_desk_id %}
The ID of the service desk linked to the request type.
{% enddocs %}

{% docs jira_deel_request_type__name %}
'Form Type' or 'Request Type' filled in when creating the Request.
{% enddocs %}

{% docs jira_deel_request_type__description %}
The description of the request type.
{% enddocs %}

{% docs jira_deel_request_type__issue_type_id %}
The ID of the issue type.
{% enddocs %}

{% docs jira_deel_request_type__project_id %}
The ID of the project.
{% enddocs %}

{% docs jira_deel_request_type__fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}






# stg_jira_deel__resolution

{% docs jira_deel_resolution__id %}
The ID of the issue resolution.
{% enddocs %}

{% docs jira_deel_resolution__name %}
The name of the issue resolution.
{% enddocs %}

{% docs jira_deel_resolution__description %}
The description of the issue resolution.
{% enddocs %}

{% docs jira_deel_resolution___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}






# stg_jira_deel__service

{% docs jira_deel_service__service_desk_id %}
The ID of the Service type.
{% enddocs %}

{% docs jira_deel_service__name %}
The name of the Service type.
{% enddocs %}

{% docs jira_deel_service__fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}





# stg_jira_deel__sla

{% docs jira_deel_sla__issue_id %}
The ID of the Issue PK.
{% enddocs %}

{% docs jira_deel_sla__sla_id %}
The ID of the SLA type.
{% enddocs %}

{% docs jira_deel_sla__goal_duration %}
SLA target time in seconds
{% enddocs %}

{% docs jira_deel_sla__elapsed_time %}
SLA elapsed time in seconds
{% enddocs %}

{% docs jira_deel_sla__sla_goal_duration_hs %}
SLA target time in hs
{% enddocs %}

{% docs jira_deel_sla__sla_remaining_time_hs %}
SLA remaining time in hs
{% enddocs %}

{% docs jira_deel_sla__elapsed_time_business_hs_open %}
SLA elapsed time in business hs
{% enddocs %}

{% docs jira_deel_sla__elapsed_time_calendar_hs_open %}
SLA elapsed time in calendar hs
{% enddocs %}

{% docs jira_deel_sla__is_sla_breached %}
True if SLA was breached
{% enddocs %}

{% docs jira_deel_sla__is_sla_paused %}
True if SLA was paused
{% enddocs %}

{% docs jira_deel_sla__is_within_calendar_hours %}
True if SLA is in calendar hours
{% enddocs %}

{% docs jira_deel_sla__is_ongoing_cycle %}
True if SLA is in ongoing cycle
{% enddocs %}

{% docs jira_deel_sla__sla_start_time %}
SLA start timestamp
{% enddocs %}

{% docs jira_deel_sla__sla_stop_time %}
SLA stop timestamp
{% enddocs %}

{% docs jira_deel_sla___fivetran_synced %}
Fivetran Synced Timestamp
{% enddocs %}




# stg_jira_deel__sprint

{% docs jira_deel_sprint__sprint_id %}
Sprint identifier.
{% enddocs %}

{% docs jira_deel_sprint__name %}
Sprint display Name in JIRA.
{% enddocs %}

{% docs jira_deel_sprint__start_date %}
Sprint start timestamp.
{% enddocs %}

{% docs jira_deel_sprint__end_date %}
Sprint end timestamp.
{% enddocs %}

{% docs jira_deel_sprint__complete_date %}
Sprint completed timestamp.
{% enddocs %}

{% docs jira_deel_sprint__board_id %}
Sprint link to board ID.
{% enddocs %}

{% docs jira_deel_sprint__goal %}
Sprint Goal Description.
{% enddocs %}

{% docs jira_deel_sprint__state %}
Sprint state status: active, closed or future.
{% enddocs %}

{% docs jira_deel_sprint___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}

{% docs jira_deel_sprint___fivetran_deleted %}
Fivetran deleted timestamp.
{% enddocs %}









# stg_jira_deel__status

{% docs jira_deel_status__id %}
The ID of the status.
{% enddocs %}

{% docs jira_deel_status__description %}
The description of the status.
{% enddocs %}

{% docs jira_deel_status__name %}
The name of the status. Status are created & defined in each project (i.e: Open, Escalated, Backlog, To Do, In Progress, Others.)
{% enddocs %}

{% docs jira_deel_status__status_category_id %}
The category ID assigned to the status.
{% enddocs %}

{% docs jira_deel_status___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}








# stg_jira_deel__status_category

{% docs jira_deel_status_category__id %}
The ID of the status category.
{% enddocs %}

{% docs jira_deel_status_category__name %}
The name of the status category. Categories are To Do, In Progress, Done.
{% enddocs %}

{% docs jira_deel_status_category___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}








# stg_jira_deel__user

{% docs jira_deel_user__id %}
The account ID of the user, which uniquely identifies the user across all Atlassian products.
{% enddocs %}

{% docs jira_deel_user__locale %}
The locale of the user. Depending on the user’s privacy setting, this may be returned as null.
{% enddocs %}

{% docs jira_deel_user__time_zone %}
The time zone specified in the user's profile. Depending on the user’s privacy setting, this may be returned as null.
{% enddocs %}

{% docs jira_deel_user__email %}
The email address of the user. Depending on the user’s privacy setting, this may be returned as null.
{% enddocs %}

{% docs jira_deel_user__name %}
User display Name.
{% enddocs %}

{% docs jira_deel_user__username %}
User Name assigned in JIRA.
{% enddocs %}

{% docs jira_deel_user__is_user_account_deactivated %}
Flags if the users' account is active or inactive at the moment. 
{% enddocs %}

{% docs jira_deel_user___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}







# stg_jira_deel__user_group

{% docs jira_deel_user_group__user_id %}
User identifier.
{% enddocs %}

{% docs jira_deel_user_group__group_name %}
All Groups the user Belongs To.
{% enddocs %}

{% docs jira_deel_user_group___fivetran_synced %}
Fivetran synced timestamp.
{% enddocs %}

# stg_jira_deel__version

{% docs jira_deel_version__version_id %}
Version PK
{% enddocs %}

{% docs jira_deel_version__project_id %}
Version Project id
{% enddocs %}

{% docs jira_deel_version__version_name %}
Version Name
{% enddocs %}

{% docs jira_deel_version__version_description %}
Version Description
{% enddocs %}

{% docs jira_deel_version__is_archived %}
True if version is archived
{% enddocs %}

{% docs jira_deel_version__is_released %}
True if version is released
{% enddocs %}

{% docs jira_deel_version__is_overdue %}
True if version is overdue
{% enddocs %}

{% docs jira_deel_version__start_date %}
Version Start Date
{% enddocs %}

{% docs jira_deel_version__release_date %}
Version Release Date
{% enddocs %}