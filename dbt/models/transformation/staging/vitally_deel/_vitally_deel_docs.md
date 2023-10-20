{% docs stg_vitally_deel_account_history__organization_key %}
Surrogate key created using organization_id and partition date. A unique key for each day and organization has a record.
{% enddocs %}

{% docs stg_vitally_deel_account_history__partition_date %}
Date in which the account data was recorded
{% enddocs %}

{% docs stg_vitally_deel_account_history__churned_reason %}
Churned reason recorded manually through Vitally UI
{% enddocs %}

{% docs stg_vitally_deel_account_history__churned_sub_reason %}
Churned subreason recorded manually through Vitally UI
{% enddocs %}

{% docs stg_vitally_deel_account_history__churned_addressable %}
Label to distinguish an addressable churn reason from an unaddressable churn reason
{% enddocs %}

{% docs stg_vitally_deel_account_history__last_churn_month %}
Most recent month that an organization had a churn event.
{% enddocs %}










{% docs stg_vitally_deel_accounts__organization_id %}
Deel's unique ID for the account
{% enddocs %}

{% docs stg_vitally_deel_accounts__account_id %}
Vitally's unique ID for the account
{% enddocs %}

{% docs stg_vitally_deel_accounts__account_owner_id %}
Vitally ID for the User that is the account owner
{% enddocs %}

{% docs stg_vitally_deel_accounts__csm_id %}
Vitally ID for the team member that is the account's CSM
{% enddocs %}

{% docs stg_vitally_deel_accounts__sf_csm_id %}
CSM ID that is pulled from the SF_CSM_ID field in Salesforce
{% enddocs %}

{% docs stg_vitally_deel_accounts__account_executive_id %}
Vitally ID for the team member that is the account's account executive
{% enddocs %}

{% docs stg_vitally_deel_accounts__poc_profile_id %}
Main POC for an account, pulled from the vitally.custom.mainUserPoc field
{% enddocs %}

{% docs stg_vitally_deel_accounts__account_name %}
Name of the account
{% enddocs %}

{% docs stg_vitally_deel_accounts__sf_csm_name %}
CSM name pulled from the SF_CSM in Salesforce
{% enddocs %}

{% docs stg_vitally_deel_accounts__sf_csm_email %}
CSM email pulled from the SF_CSM_EMAIL in Salesforce
{% enddocs %}

{% docs stg_vitally_deel_accounts__obm_email %}
OBM email pulled from the sfdc.Onboarding_Manager_Account_Owner__r.Email field
{% enddocs %}

{% docs stg_vitally_deel_accounts__obm_manager_email %}
OBM email pulled from the sfdc.OBMManagerEmail_fx__c field
{% enddocs %}

{% docs stg_vitally_deel_accounts__status %}
Churn Status field representing if a client is churned, not churned, or not yet generating SaaS revenue.
{% enddocs %}

{% docs stg_vitally_deel_accounts__handoff_tier %}
Tier passed from field vitally.custom.handoffTier in Vitally
{% enddocs %}

{% docs stg_vitally_deel_accounts__cs_customer_tier %}
Tier value captured in the sfdc.CS_Customer_Tier__c field
{% enddocs %}

{% docs stg_vitally_deel_accounts__onboarding_status %}
Status field for onboarding pulled from the vitally.custom.onboardingComplete field in Vitally
{% enddocs %}

{% docs stg_vitally_deel_accounts__mrr %}
Monthly recurring revenue for the account
{% enddocs %}

{% docs stg_vitally_deel_accounts__nps_promoter_count %}
The number of users at the account with a last NPS score of 9 or 10
{% enddocs %}

{% docs stg_vitally_deel_accounts__nps_passive_count %}
The number of users at the account with a last NPS score of 7 or 8
{% enddocs %}

{% docs stg_vitally_deel_accounts__nps_detractor_count %}
The number of users at the account with a last NPS score <= 6
{% enddocs %}

{% docs stg_vitally_deel_accounts__user_count %}
The number of users at the account
{% enddocs %}

{% docs stg_vitally_deel_accounts__health_score %}
The account's current health score (0-10)
{% enddocs %}

{% docs stg_vitally_deel_accounts__nps_score %}
The NPS score for the account across all its users (-100 to 100)
{% enddocs %}

{% docs stg_vitally_deel_accounts__eors_first_pay_cycle %}
Number of EORs to have active and paid by first pay cycle, pulled from the vitally.custom.obmEoRsFirstPayCycle field
{% enddocs %}

{% docs stg_vitally_deel_accounts__ics_first_pay_cycle %}
Number of ICs to have active and paid by first pay cycle, pulled from the vitally.custom.obmICsFirstPayCycle field
{% enddocs %}

{% docs stg_vitally_deel_accounts__shield_first_pay_cycle %}
Number of Shielded contracts to have active and paid by first pay cycle, pulled from the vitally.custom.obmShieldFirstPayCycle field
{% enddocs %}

{% docs stg_vitally_deel_accounts__hris_first_pay_cycle %}
Number of HRIS contracts to have active and paid by first pay cycle, pulled from the vitally.custom.hrisFirstPayCycle field
{% enddocs %}

{% docs stg_vitally_deel_accounts__pts_target_active_contracts %}
Calculation to sum all first pay cycle inputs
{% enddocs %}

{% docs stg_vitally_deel_accounts__initial_mrr %}
Initial MRR value pulled from Salesforce sfdc.Initial_MRR__c field
{% enddocs %}

{% docs stg_vitally_deel_accounts__is_contacted_in_last_30d %}
TRUE if last_outbound_message_at is within the last 30 days
{% enddocs %}

{% docs stg_vitally_deel_accounts__has_responded_in_last_30d %}
TRUE if last_inbound_message_at is within the last 30 days
{% enddocs %}

{% docs stg_vitally_deel_accounts__has_csm_sent_in_last_30d %}
TRUE if last_csm_message_sent_at is within the last 30 days
{% enddocs %}

{% docs stg_vitally_deel_accounts__has_csm_received_in_last_30d %}
TRUE if last_csm_message_received_at is within the last 30 days
{% enddocs %}

{% docs stg_vitally_deel_accounts__is_onboarding_abandonment_addressable %}
Boolean field pulled from the custom vitally.custom.onboardingAbandonmentAddressable field in vitally
{% enddocs %}

{% docs stg_vitally_deel_accounts__is_onboarding_abandoned %}
Boolean field pulled from the custom vitally.custom.onboardingAbandonment field in vitally
{% enddocs %}

{% docs stg_vitally_deel_accounts__is_organization_churned_vitally %}
TRUE if organization has a churned_at value present
{% enddocs %}

{% docs stg_vitally_deel_accounts__trial_end_date %}
Datetime the account's trial is set to end
{% enddocs %}

{% docs stg_vitally_deel_accounts__next_renewal_date %}
Datetime the account is next set to renew their subscription
{% enddocs %}

{% docs stg_vitally_deel_accounts__pts_target_first_payment_date %}
Date input pulled from the vitally.custom.targetFirstPaymentDate field in Vitally
{% enddocs %}

{% docs stg_vitally_deel_accounts__onboarding_complete_date %}
Date input pulled from the vitally.custom.onboardingCompleteDate field in Vitally
{% enddocs %}

{% docs stg_vitally_deel_accounts__obm_assigned_date %}
Date that the OBM was assigned to the account (cloned from the OBM Date Assigned field)
{% enddocs %}

{% docs stg_vitally_deel_accounts__onboarding_abandonment_date %}
Date input pulled from the vitally.custom.onboardingAbandonmentDate field in Vitally
{% enddocs %}

{% docs stg_vitally_deel_accounts__churned_at %}
Datetime the account churned - based on vitally process
{% enddocs %}

{% docs stg_vitally_deel_accounts__first_seen_at %}
Datetime the account was first active in your product
{% enddocs %}

{% docs stg_vitally_deel_accounts__last_outbound_message_at %}
Datetime someone on your team last sent the account a message
{% enddocs %}

{% docs stg_vitally_deel_accounts__last_seen_at %}
Datetime the account was last active in your product
{% enddocs %}

{% docs stg_vitally_deel_accounts__onboarding_check_list_completed_at %}
Datetime for when all steps on the platform onboarding checklist are completed.
{% enddocs %}


{% docs stg_vitally_deel_accounts__last_inbound_message_at %}
Datetime a user at the account last sent your team a message
{% enddocs %}

{% docs stg_vitally_deel_accounts__last_csm_message_received_at %}
Timestamp that a CSM last received a message to the account (cloned from the CSM Last Received Message field)
{% enddocs %}

{% docs stg_vitally_deel_accounts__last_csm_message_sent_at %}
Timestamp that a CSM last sent a message to the account (cloned from the CSM Last Sent Message field)
{% enddocs %}

{% docs stg_vitally_deel_accounts__created_at %}
Datetime the account was created
{% enddocs %}

{% docs stg_vitally_deel_accounts__updated_at %}
{% enddocs %}

{% docs stg_vitally_deel_accounts__dbt_updated_at %}
Datetime the account was last updated
{% enddocs %}

{% docs stg_vitally_deel_accounts__key_roles %}
Array of objects, with each object representing a teammate assigned to a key role for the account. Each object has a vitallyUser field that references the Admin assigned to the key role and a keyRole field that details with key role the Admin is assigned to.
{% enddocs %}

{% docs stg_vitally_deel_accounts__traits %}
Set of key-value pairs to attach to the account
{% enddocs %}

{% docs stg_vitally_deel_accounts__segments %}
Array of segments (id,name)
{% enddocs %}










{% docs stg_vitally_deel_admins__user_id %}
Vitally's unique ID for the Admin
{% enddocs %}

{% docs stg_vitally_deel_admins__name %}
The full name of the Admin
{% enddocs %}

{% docs stg_vitally_deel_admins__email %}
The email of the Admin
{% enddocs %}

{% docs stg_vitally_deel_admins__license_status %}
The current license status of the Admin
* active
* deactivated
* auto-created
{% enddocs %}

{% docs stg_vitally_deel_admins__dbt_updated_at %}
Timestamp that the last record was last updated in our database.
{% enddocs %}










{% docs stg_vitally_deel_category__category_id %}
Vitally's unique ID for the Category
{% enddocs %}

{% docs stg_vitally_deel_category__name %}
The full name of the Category
{% enddocs %}

{% docs stg_vitally_deel_category__created_at %}
Timestamp the Vitally Category was created
{% enddocs %}

{% docs stg_vitally_deel_category__updated_at %}
Timestamp the Vitally Category was last altered
{% enddocs %}

{% docs stg_vitally_deel_category__dbt_updated_at %}
Timestamp that the record was last updated in our database.
{% enddocs %}











{% docs stg_vitally_deel_conversations__conversation_id %}
Vitally's unique ID for the Conversation
{% enddocs %}

{% docs stg_vitally_deel_conversations__external_id %}
Deel Team's unique ID for the Conversation
{% enddocs %}

{% docs stg_vitally_deel_conversations__subject %}
The subject of the Conversation.
{% enddocs %}

{% docs stg_vitally_deel_conversations__created_at %}
Timestamp that the conversation was created in Vitally.
{% enddocs %}

{% docs stg_vitally_deel_conversations__updated_at %}
Timestamp that the conversation was last updated in Vitally.
{% enddocs %}

{% docs stg_vitally_deel_conversations__dbt_updated_at %}
Timestamp that the conversation was last updated in our database.
{% enddocs %}









{% docs stg_vitally_deel_notes__note_id %}
Vitally's unique ID for the Note
{% enddocs %}

{% docs stg_vitally_deel_notes__account_id %}
The ID of the Vitally Account to associate the Note with. Not to be confused with an External ID, this is the Vitally Account ID
{% enddocs %}

{% docs stg_vitally_deel_notes__category_id %}
The ID of the Vitally Note Category the Note belongs to
{% enddocs %}

{% docs stg_vitally_deel_notes__author_id %}
The ID of the Vitally Admin who is assigned the object
{% enddocs %}

{% docs stg_vitally_deel_notes__vitally_link %}
External link to view the object in the Vitally UI
{% enddocs %}

{% docs stg_vitally_deel_notes__subject %}
The subject or title of the object
{% enddocs %}

{% docs stg_vitally_deel_notes__note %}
The text body of the object, may include HTML
{% enddocs %}

{% docs stg_vitally_deel_notes__stage %}
CSQL stage pulled from the vitally.custom.stage field in Vitally
{% enddocs %}

{% docs stg_vitally_deel_notes__false_handoff_reason %}
String value pulled from the vitally.custom.falseHandoffReason field in Vitally
{% enddocs %}

{% docs stg_vitally_deel_notes__note_saas_drop_reason %}
Reason selected for custom field - vitally.custom.reasonForDropInSaaS
{% enddocs %}

{% docs stg_vitally_deel_notes__note_saas_drop_reason_details %}
Reason details entered into custom field - vitally.custom.detailedReasonDropInSaaSRevenue
{% enddocs %}

{% docs stg_vitally_deel_notes__number_of_eors %}
Forecasted EORs to off-board, pulled from the vitally.custom.ofEoRsMovingToEntity field in Vitally
{% enddocs %}

{% docs stg_vitally_deel_notes__is_qbr_declined %}
TRUE if the business review note has a value of true for custom field, vitally.custom.declinedQbrMeeting  
{% enddocs %}

{% docs stg_vitally_deel_notes__offboarding_date %}
Date value pulled from the vitally.custom.offBoardingDate field in Vitally
{% enddocs %}

{% docs stg_vitally_deel_notes__note_date %}
The date-time of when the Note was created
{% enddocs %}

{% docs stg_vitally_deel_notes__completed_date %}
Displays the note_date (due_date) if the note_date is prior to the current date. Under the assumption that notes are rescheduled when incomplete.
{% enddocs %}

{% docs stg_vitally_deel_notes__created_at %}
Datetime the Note was created
{% enddocs %}

{% docs stg_vitally_deel_notes__updated_at %}
Datetime the Note was last updated
{% enddocs %}

{% docs stg_vitally_deel_notes__archived_at %}
Datetime the Note was deleted
{% enddocs %}

{% docs stg_vitally_deel_notes__dbt_updated_at %}
Timestamp that the record was last updated in our database.
{% enddocs %}

{% docs stg_vitally_deel_notes__traits %}
A key-value JSON object of custom note traits. See below for more details.
{% enddocs %}

{% docs stg_vitally_deel_notes__tags %}
An array of string tags to associate to the note
{% enddocs %}

{% docs stg_vitally_deel_notes__note_outcome %}
Outcome of collaboration with client captured in the vitally.custom.outcome field
{% enddocs %}

{% docs stg_vitally_deel_notes__note_integrations_recommended %}
Array of recommended integrations captured in the vitally.custom.integrationsRecommended field
{% enddocs %}









{% docs stg_vitally_deel_tasks__task_id %}
Vitally's unique ID for the Task
{% enddocs %}

{% docs stg_vitally_deel_tasks__account_id %}
The ID of the Vitally Account the Task is for
{% enddocs %}

{% docs stg_vitally_deel_tasks__category_id %}
The ID of the Vitally Note Category the Note belongs to
{% enddocs %}

{% docs stg_vitally_deel_tasks__assigned_to %}
The ID of the Vitally Admin who is assigned to the Task
{% enddocs %}

{% docs stg_vitally_deel_tasks__completed_by %}
The ID of the Vitally Admin who completed to the Task
{% enddocs %}

{% docs stg_vitally_deel_tasks__vitally_link %}
External link to view the object in the Vitally UI
{% enddocs %}

{% docs stg_vitally_deel_tasks__name %}
The subject or title of the Task
{% enddocs %}

{% docs stg_vitally_deel_tasks__description %}
The body of the Task, may include HTML
{% enddocs %}

{% docs stg_vitally_deel_tasks__project_name %}
Extracted title to the task's project
{% enddocs %}

{% docs stg_vitally_deel_tasks__is_task_completed %}
Returns TRUE if there completed date is present for a task
{% enddocs %}

{% docs stg_vitally_deel_tasks__is_task_late %}
Returns TRUE when a vitally task is completed after its due date, OR if it is incomplete and past its due date
{% enddocs %}

{% docs stg_vitally_deel_tasks__is_task_overdue %}
Returns TRUE if due date is prior to current date and task is not completed.
{% enddocs %}

{% docs stg_vitally_deel_tasks__is_task_missing_due_date %}
Returns TRUE if a vitally task is missing a due date
{% enddocs %}

{% docs stg_vitally_deel_tasks__is_task_open %}
Returns TRUE if due date is in the future and a task is incomplete
{% enddocs %}

{% docs stg_vitally_deel_tasks__due_date %}
The date-time of when the object is due
{% enddocs %}

{% docs stg_vitally_deel_tasks__completed_date %}
Truncated date for the completed_at timestamp
{% enddocs %}

{% docs stg_vitally_deel_tasks__completed_at %}
The timestamp of when the Task was completed
{% enddocs %}

{% docs stg_vitally_deel_tasks__created_at %}
Datetime the Task was created
{% enddocs %}

{% docs stg_vitally_deel_tasks__updated_at %}
Datetime the Task was last updated
{% enddocs %}

{% docs stg_vitally_deel_tasks__archived_at %}
Datetime the Task was deleted
{% enddocs %}

{% docs stg_vitally_deel_tasks__tags %}
An array of string tags to associate to the note
{% enddocs %}

{% docs stg_vitally_deel_tasks__traits %}
A key-value JSON object of custom note traits. See below for more details.
{% enddocs %}

{% docs stg_vitally_deel_tasks__projects %}
An array of project IDs and names { id, name }[]
{% enddocs %}

{% docs stg_vitally_deel_tasks__dbt_updated_at %}
Timestamp that the record was last updated in our database.
{% enddocs %}

{% docs stg_vitally_deel_tasks__project_id %}
Project ID that the task is connected to in Vitally.
{% enddocs %}










{% docs stg_vitally_deel_users__vitally_user_id %}
Vitally's unique ID for the User
{% enddocs %}

{% docs stg_vitally_deel_users__profile_id %}
Deel's profile ID for the user in Vitally
{% enddocs %}

{% docs stg_vitally_deel_users__name %}
Name of the User
{% enddocs %}

{% docs stg_vitally_deel_users__email %}
The email of the User
{% enddocs %}

{% docs stg_vitally_deel_users__avatar %}
A URL for the User's avatar
{% enddocs %}

{% docs stg_vitally_deel_users__nps_last_feedback %}
The text feedback of the last NPS response submitted by the User
{% enddocs %}

{% docs stg_vitally_deel_users__nps_last_score %}
Score (0-10) of the last NPS response submitted by the User
{% enddocs %}

{% docs stg_vitally_deel_users__is_unsubscribed_from_conversations %}
Boolean set to true if the User has chosen to unsubscribe
{% enddocs %}

{% docs stg_vitally_deel_users__joined_at %}
{% enddocs %}

{% docs stg_vitally_deel_users__last_seen_at %}
Datetime the User was last active in your product
{% enddocs %}

{% docs stg_vitally_deel_users__deactivated_at %}
Datetime of when User was deactivated
{% enddocs %}

{% docs stg_vitally_deel_users__first_known_at %}
Datetime the User was first active in your product
{% enddocs %}

{% docs stg_vitally_deel_users__last_inbound_message_at %}
Datetime of the last inbound message from this User
{% enddocs %}

{% docs stg_vitally_deel_users__last_outbound_message_at %}
Datetime of the last outbound message to this User
{% enddocs %}

{% docs stg_vitally_deel_users__nps_last_responded_at %}
Datetime of last submitted NPS Responses
{% enddocs %}

{% docs stg_vitally_deel_users__created_at %}
Datetime the User was created
{% enddocs %}

{% docs stg_vitally_deel_users__updated_at %}
Datetime the User was last updated
{% enddocs %}

{% docs stg_vitally_deel_users__segments %}
Array of segments (id,name)
{% enddocs %}

{% docs stg_vitally_deel_users__accounts %}
Array of Account IDs assigned by Vitally
{% enddocs %}

{% docs stg_vitally_deel_users__traits %}
Set of key-value pairs to attach to the account
{% enddocs %}









{% docs stg_vitally_deel_projects__project_id %}
Vitally's unique ID for the Project
{% enddocs %}

{% docs stg_vitally_deel_projects__organization_id %}
Internal Deel Organization ID.
{% enddocs %}

{% docs stg_vitally_deel_projects__owner_id %}
The ID of the Vitally Admin who owns the Project
{% enddocs %}

{% docs stg_vitally_deel_projects__project_category_id %}
The ID of the Vitally Project Category.
{% enddocs %}

{% docs stg_vitally_deel_projects__project_status_id %}
The ID of the Vitally Project Status.
{% enddocs %}

{% docs stg_vitally_deel_projects__vitally_link %}
Custom link to the Vitally Project external UI.
{% enddocs %}

{% docs stg_vitally_deel_projects__project_name %}
The name of the project.
{% enddocs %}

{% docs stg_vitally_deel_projects__project_status %}
Name of status that the project is in.
{% enddocs %}

{% docs stg_vitally_deel_projects__project_category %}
The name of the Project's category.
{% enddocs %}

{% docs stg_vitally_deel_projects__country %}
Country Name recorded as a custom trait on project object. Recorded through custom trait - vitally.custom.gp.
{% enddocs %}

{% docs stg_vitally_deel_projects__duration_in_days %}
The number of days between the project's start date and its completion date. If the project is not completed yet, then the current date is used.
{% enddocs %}

{% docs stg_vitally_deel_projects__employees_onboarded %}
Count of employee onboarded in a GP project. Custom trait from - vitally.custom.onboarded.
{% enddocs %}

{% docs stg_vitally_deel_projects__target_start_date %}
The date the Project is targeted to start.
{% enddocs %}

{% docs stg_vitally_deel_projects__actual_start_date %}
The date the Project was actually started
{% enddocs %}

{% docs stg_vitally_deel_projects__actual_completion_date %}
The date the Project was actually completed.
{% enddocs %}

{% docs stg_vitally_deel_projects__target_completion_date %}
The date the Project is targeted to complete.
{% enddocs %}

{% docs stg_vitally_deel_projects__planned_go_live_date %}
Planned Go Live Date recorded as a custom trait on project object. From custom trait - vitally.custom.gpDate.
{% enddocs %}

{% docs stg_vitally_deel_projects__actual_go_live_date %}
Actual Go Live Date recorded as a custom trait on project object. From custom trait - vitally.custom.actualGoLiveDate.
{% enddocs %}

{% docs stg_vitally_deel_projects__is_project_planned_go_live_set %}
True if the planned_go_live_date is not null.
{% enddocs %}

{% docs stg_vitally_deel_projects__is_project_actual_go_live_set %}
True if the actual_go_live_date field is not null.
{% enddocs %}

{% docs stg_vitally_deel_projects__is_project_actual_go_live_by_planned_go_live %}
True if the actual_go_live_date is less than or equal to the planned_go_live_date.
{% enddocs %}

{% docs stg_vitally_deel_projects__is_project_abandoned %}
True if the project status is equal to 'Cancelled'.
{% enddocs %}

{% docs stg_vitally_deel_projects__is_project_active %}
True if the project status is equal to 'On Track'.
{% enddocs %}

{% docs stg_vitally_deel_projects__archived_at %}
Datetime the Project was deleted.
{% enddocs %}

{% docs stg_vitally_deel_projects__created_at %}
Datetime the Project was created.
{% enddocs %}

{% docs stg_vitally_deel_projects__updated_at %}
Timestamp the Project was last updated.
{% enddocs %}

{% docs stg_vitally_deel_projects__is_project_completed %}
Returns TRUE if the actual_completion_date is not null.
{% enddocs %}

{% docs stg_vitally_deel_projects__project_entity_id %}
The Deel Entity ID passed to the project through custom trait - vitally.custom.entityId.
{% enddocs %}
