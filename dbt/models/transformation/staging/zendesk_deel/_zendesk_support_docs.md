
# stg_zendesk_support_deel__help_support_fast_lane

{% docs gsheet_deel_help_support_fast_lane__id_row %}
Gsheet Primary Key
{% enddocs %}

{% docs gsheet_deel_help_support_fast_lane__requester %}
Escalation Requester
{% enddocs %}

{% docs gsheet_deel_help_support_fast_lane__created_time %}
Escalation Timestamp
{% enddocs %}

{% docs gsheet_deel_help_support_fast_lane__requester_department %}
Requester Department
{% enddocs %}

{% docs gsheet_deel_help_support_fast_lane__reason_for_fast_lane %}
Reason to request Fast Lane Escalation
{% enddocs %}

{% docs gsheet_deel_help_support_fast_lane__support_category %}
Indicates if its a Fast Lane or Company Trust
{% enddocs %}

{% docs gsheet_deel_help_support_fast_lane__zendesk_link %}
zendesk ticket id
{% enddocs %}

{% docs gsheet_deel_help_support_fast_lane__zendesk_ticket_link %}
zendesk ticket link
{% enddocs %}

{% docs gsheet_deel_help_support_fast_lane__jira_link %}
jira issue id
{% enddocs %}

{% docs gsheet_deel_help_support_fast_lane__jira_issue_link %}
jira issue link
{% enddocs %}

{% docs gsheet_deel_help_support_fast_lane__jira_assignee %}
Jira Issue Assignee
{% enddocs %}

{% docs gsheet_deel_help_support_fast_lane__customer_email %}
Customer Email
{% enddocs %}

{% docs gsheet_deel_help_support_fast_lane__admin_contract_link %}
Link to Contract in Admin
{% enddocs %}


{% docs gsheet_deel_help_support_fast_lane__issue_description %}
Issue Description
{% enddocs %}

{% docs gsheet_deel_help_support_fast_lane__approver %}
Escalation Approver
{% enddocs %}

{% docs gsheet_deel_help_support_fast_lane__approval_time %}
Approval timestamp
{% enddocs %}          

{% docs gsheet_deel_help_support_fast_lane__company_trust_source %}
Source of Company Trust cases
{% enddocs %}

{% docs gsheet_deel_help_support_fast_lane__company_trust_main_issue_driver %}
Company Trust issue type
{% enddocs %} 

{% docs gsheet_deel_help_support_fast_lane__reviews_team_approval_status %}
Reviews Team status to Approve or Decline the request
{% enddocs %} 







# stg_zendesk_support_deel__brands

{% docs zendesk_support_deel_brands__brand_id %}
The ID automatically assigned when the brand is created
{% enddocs %}

{% docs zendesk_support_deel_brands__active %}
Boolean if the brand is set as active
{% enddocs %}

{% docs zendesk_support_deel_brands__brand_url %}
The url of the brand
{% enddocs %}

{% docs zendesk_support_deel_brands__default %}
Boolean if its the brand the default brand for this account
{% enddocs %}

{% docs zendesk_support_deel_brands__name %}
The name of the brand
{% enddocs %}

{% docs zendesk_support_deel_brands__subdomain %}
The subdomain of the brand
{% enddocs %}

{% docs zendesk_support_deel_brands__url %}
The API url of this brand
{% enddocs %}






# stg_zendesk_support_deel__calls_metrics

{% docs zendesk_support_deel_calls_metrics__call_metric_id %}
Primary Key Automatically assigned when the call is created
{% enddocs %}

{% docs zendesk_support_deel_calls_metrics__direction %}
Inbound or outbound. The agent or customer who initialized the call
{% enddocs %}

{% docs zendesk_support_deel_calls_metrics__completion_status %}
Status of the call. Allowed values are "completed", "abandoned_in_queue", "abandoned_in_ivr", "abandoned_in_voicemail", "abandoned_on_hold", "pending_voicemail", or "failed"
{% enddocs %}

{% docs zendesk_support_deel_calls_metrics__call_recording_consent %}
Call recording consent value configured for the phone number. Allowed values are "always", "opt_in", "opt_out" or "never"
{% enddocs %}

{% docs zendesk_support_deel_calls_metrics__duration %}
Call duration in seconds
{% enddocs %}

{% docs zendesk_support_deel_calls_metrics__wait_time %}
How long in seconds the customer was in the call before an agent answered
{% enddocs %}

{% docs zendesk_support_deel_calls_metrics__hold_time %}
Sum of how long in seconds the customer was placed on hold by an agent(s)
{% enddocs %}

{% docs zendesk_support_deel_calls_metrics__talk_time %}
Sum of how long in seconds the customer was in conference with an agent(s). If a call is not accepted by an agent this will be 0
{% enddocs %}

{% docs zendesk_support_deel_calls_metrics__time_to_answer%}
How long in seconds the customer waited for an agent to answer after hearing the Available agents greeting
{% enddocs %}

{% docs zendesk_support_deel_calls_metrics__wrap_up_time %}
Sum of how long in seconds the agent(s) spent in wrap up
{% enddocs %}

{% docs zendesk_support_deel_calls_metrics__consultation_time %}
Sum of how long in seconds agents consulted with each other while the customer was on hold
{% enddocs %}

{% docs zendesk_support_deel_calls_metrics__phone_number %}
Talk phone associated with the call. If this a digital line, the digital line nickname.
{% enddocs %}

{% docs zendesk_support_deel_calls_metrics__created_at %}
When the call was created
{% enddocs %}

{% docs zendesk_support_deel_calls_metrics__updated_at %}
When the call object was last updated
{% enddocs %}









# stg_zendesk_support_deel__forum_topics

{% docs zendesk_support_deel_forum_topics__forum_topic_id %}
Automatically assigned when the topic is created
{% enddocs %}

{% docs zendesk_support_deel_forum_topics__name %}
The name of the topic
{% enddocs %}

{% docs zendesk_support_deel_forum_topics__description %}
The description of the topic. By default an empty string
{% enddocs %}









# stg_zendesk_support_deel__groups

{% docs zendesk_support_deel_groups__group_id %}
Automatically assigned when the group is created
{% enddocs %}

{% docs zendesk_support_deel_groups__created_at %}
The time the group was created
{% enddocs %}

{% docs zendesk_support_deel_groups__name %}
The name of the group
{% enddocs %}

{% docs zendesk_support_deel_groups__updated_at %}
The time of the last update of the group
{% enddocs %}

{% docs zendesk_support_deel_groups__url %}
The API url of the group
{% enddocs %}








# stg_zendesk_support_deel__groups_members

{% docs zendesk_support_deel_groups_members__group_member_id %}
Automatically assigned upon creation
{% enddocs %}











# stg_api_zendesk_support_deel__jira_links

{% docs stg_zendesk_support_deel_jira_links__link_id %}
Automatically assigned when the link is created
{% enddocs %}


{% docs stg_zendesk_support_deel_jira_links__created_at %}
Timestamp when the link is created
{% enddocs %}

{% docs stg_zendesk_support_deel_jira_links__updated_at %}
Timestamp when the link is updated
{% enddocs %}


{% docs stg_zendesk_support_deel_jira_links__ticket_id %}
Zendesk unique ticket id connected to the JIRA Issue
{% enddocs %}

{% docs stg_zendesk_support_deel_jira_links__issue_id %}
JIRA Issue id connected to the Zendesk Ticket
{% enddocs %}

{% docs stg_zendesk_support_deel_jira_links__issue_key %}
JIRA Issue key connected to the Zendesk Ticket
{% enddocs %}

{% docs stg_zendesk_support_deel_jira_links__url %}
URL to Zendesk API with connected tickets
{% enddocs %}











# stg_zendesk_support_deel__organizations

{% docs zendesk_support_deel_organizations__organization_id %}
Automatically assigned when the organization is created
{% enddocs %}

{% docs zendesk_support_deel_organizations__created_at %}
The time the organization was created
{% enddocs %}

{% docs zendesk_support_deel_organizations__details %}
Any details obout the organization, such as the address
{% enddocs %}

{% docs zendesk_support_deel_organizations__external_id %}
A unique external id to associate organizations to an external record. The id is case-insensitive. For example, "company1" and "Company1" are considered the same
{% enddocs %}

{% docs zendesk_support_deel_organizations__name %}
A unique name for the organization
{% enddocs %}

{% docs zendesk_support_deel_organizations__notes %}
Any notes you have about the organization
{% enddocs %}

{% docs zendesk_support_deel_organizations__shared_comments %}
End users in this organization are able to see each other's comments on tickets
{% enddocs %}

{% docs zendesk_support_deel_organizations__shared_tickets %}
End users in this organization are able to see each other's tickets
{% enddocs %}

{% docs zendesk_support_deel_organizations__updated_at %}
The time of the last update of the organization
{% enddocs %}

{% docs zendesk_support_deel_organizations__url %}
The API url of this organization
{% enddocs %}









# stg_zendesk_support_deel__organizations_members

{% docs zendesk_support_deel_organizations_members__organization_member_id %}
Automatically assigned when the organization member is created
{% enddocs %}









# stg_zendesk_support_deel__satisfaction_rating

{% docs zendesk_support_deel_satisfaction_rating__score %}
Rating given as enduser feedback
{% enddocs %}

{% docs zendesk_support_deel_satisfaction_rating__comment %}
Enduser Comment about the rating given
{% enddocs %}

{% docs zendesk_support_deel_satisfaction_rating__created_at %}
Timestamp showing when the rating was created
{% enddocs %}









# stg_zendesk_support_deel__sla_policy_history

{% docs zendesk_support_deel_tickets_sla_policy_history__updated_at %} 
The time of the last update of the SLA policy
{% enddocs %}

{% docs zendesk_support_deel_tickets_sla_policy_history__title %} 
The title of the SLA policy
{% enddocs %}

{% docs zendesk_support_deel_tickets_sla_policy_history__description %} 
The description of the SLA policy
{% enddocs %}

{% docs zendesk_support_deel_tickets_sla_policy_history__created_at %} 
The time the SLA policy was created
{% enddocs %}









# stg_zendesk_support_deel__sla_policy_metric_history

{% docs zendesk_support_deel_tickets_sla_policy_metric_history__updated_at %} 
The time of the last update of the SLA policy
{% enddocs %}

{% docs zendesk_support_deel_tickets_sla_policy_metric_history__priority %} 
TPriority that a ticket must match
{% enddocs %}

{% docs zendesk_support_deel_tickets_sla_policy_metric_history__metric %} 
The definition of the time that is being measured
{% enddocs %}

{% docs zendesk_support_deel_tickets_sla_policy_metric_history__target %} 
The time within which the end-state for a metric should be met
{% enddocs %}

{% docs zendesk_support_deel_tickets_sla_policy_metric_history__business_hours %} 
Boolean indicates whether the metric targets are being measured in business hours or calendar hours
{% enddocs %}








# stg_zendesk_support_deel__tickets_comments

{% docs zendesk_support_deel_tickets_comments__comment_id %} 
Primary key. Automatically assigned when the ticket is created
{% enddocs %}

{% docs zendesk_support_deel_tickets_comments__created %} 
Timestamp for comment creation
{% enddocs %}

{% docs zendesk_support_deel_tickets_comments__body %} 
Message body. Full text detail
{% enddocs %}

{% docs zendesk_support_deel_tickets_comments__facebook_comment %} 
Shows the details for facebook messages
{% enddocs %}

{% docs zendesk_support_deel_tickets_comments__public %} 
Boolean to flag if the message is public
{% enddocs %}

{% docs zendesk_support_deel_tickets_comments__tweet %} 
Shows Tweet message detail
{% enddocs %}

{% docs zendesk_support_deel_tickets_comments__voice_comment %} 
Shows voice comment message detail
{% enddocs %}








# stg_zendesk_support_deel__tickets_custom_fields

{% docs zendesk_support_deel__tickets_custom_fields__custom_field_id %} 
Primary key. Automatically assigned when the Custom Field is created
{% enddocs %}

{% docs zendesk_support_deel__tickets_custom_fields__title %} 
Custom Field Title
{% enddocs %}

{% docs zendesk_support_deel__tickets_custom_fields__type %} 
Custom Field Type
{% enddocs %}








# stg_zendesk_support_deel__tickets_field_admin_tag

{% docs stg_zendesk_support_deel__tickets_field_admin_tag__admin_tag_id %} 
Automatically assigned when the ticket is created
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_field_admin_tag__value %} 
Shows the custom dropdown value name 
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_field_admin_tag__index %} 
Shows the custom dropdown value index in the Ticket - Tickets can have multiple values for this Dropdown
{% enddocs %}



# stg_zendesk_support_deel__tickets_field_history

{% docs zendesk_support_deel_tickets_field_history__field_name %} 
Shows the name for the updated field
{% enddocs %}

{% docs zendesk_support_deel_tickets_field_history__updated %} 
Timestamp for the moment the update happened
{% enddocs %}

{% docs zendesk_support_deel_tickets_field_history__is_update_active %} 
Boolean indicating if this field update is still active
{% enddocs %}

{% docs zendesk_support_deel_tickets_field_history___fivetran_synced %} 
Timestamp for the moment the fivetran sync happened
{% enddocs %}

{% docs zendesk_support_deel_tickets_field_history__user_id %} 
Unique identifier of the user that triggered the change
{% enddocs %}


# stg_zendesk_support_deel__tickets_field_option

{% docs zendesk_support_deel_tickets_field_option__default %} 
Boolean indicating if this option is the default value for a specific field
{% enddocs %}

{% docs zendesk_support_deel_tickets_field_option__name %} 
Shows the option name - how it shows in zendesk
{% enddocs %}

{% docs zendesk_support_deel_tickets_field_option__value %} 
Shows the value option - how it shows in Database
{% enddocs %}

{% docs zendesk_support_deel_tickets_field_option__ticket_custom_field_id %} 
Related custom field id to this option field
{% enddocs %}

# stg_zendesk_support_deel__tickets_field_profile_type

{% docs stg_zendesk_support_deel__tickets_field_profile_type__profile_type_id %} 
Automatically assigned when the ticket is created
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_field_profile_type__value %} 
Shows the custom dropdown value name 
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_field_profile_type__index %} 
Shows the custom dropdown value index in the Ticket - Tickets can have multiple values for this Dropdown
{% enddocs %}








# stg_zendesk_support_deel__tickets_field_sf_customer_tier

{% docs stg_zendesk_support_deel__tickets_field_sf_customer_tier__sf_customer_tier_id %} 
Automatically assigned when the ticket is created
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_field_sf_customer_tier__value %} 
Shows the custom dropdown value name 
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_field_sf_customer_tier__index %} 
Shows the custom dropdown value index in the Ticket - Tickets can have multiple values for this Dropdown
{% enddocs %}









# stg_zendesk_support_deel__tickets_field_sf_team_size_category

{% docs stg_zendesk_support_deel__tickets_field_sf_team_size_category__sf_team_size_category_id %} 
Automatically assigned when the ticket is created
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_field_sf_team_size_category__value %} 
Shows the custom dropdown value name 
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_field_sf_team_size_category__index %} 
Shows the custom dropdown value index in the Ticket - Tickets can have multiple values for this Dropdown
{% enddocs %}








# stg_zendesk_support_deel__tickets_form_history

{% docs zendesk_support_deel_tickets_form_history__form_id %} 
Automatically assigned when the ticket is created
{% enddocs %}

{% docs zendesk_support_deel_tickets__name %} 
Shows the form name option 
{% enddocs %}

{% docs zendesk_support_deel_tickets_form_history__display_name %} 
Shows the form name option - how it is displayed in Zendesk
{% enddocs %}

{% docs zendesk_support_deel_tickets_form_history__is_end_user_visible %} 
True if visible to enduser
{% enddocs %}

{% docs zendesk_support_deel_tickets_form_history__is_active %} 
True if is active
{% enddocs %}

{% docs zendesk_support_deel_tickets_form_history__updated_at %} 
Timestamp with last update
{% enddocs %}

{% docs zendesk_support_deel_tickets_form_history__created_at %} 
Timestamp with creation time
{% enddocs %}








# stg_zendesk_support_deel__tickets_sla_policy

{% docs zendesk_support_deel_tickets_sla_policy__sla_policy_id %} 
SLA Key assigned when the ticket is created
{% enddocs %}

{% docs zendesk_support_deel_tickets_sla_policy__policy_applied_at %} 
The time of the last update of the SLA policy for each ticket
{% enddocs %}








# stg_zendesk_support_deel__tickets_tag

{% docs zendesk_support_deel_tickets_tag__tag %} 
Tags currently applied to each ticket
{% enddocs %}









# stg_zendesk_support_deel__tickets_tag_history

{% docs zendesk_support_deel_tickets_tag_history__tagged %}
Flags if the the ticket has a certain tag (true/false)
{% enddocs %}

{% docs zendesk_support_deel_tickets_tag_history__updated %}
Timestamp showing when the tag was updated
{% enddocs %}








# stg_zendesk_support_deel__users

{% docs zendesk_support_deel_users__user_id %}
Primary Key Automatically assigned when the user is created
{% enddocs %}

{% docs zendesk_support_deel_users__name %}
The user's name
{% enddocs %}

{% docs zendesk_support_deel_users__active %}
false if the user has been deleted
{% enddocs %}

{% docs zendesk_support_deel_users__alias %}
An alias displayed to end users
{% enddocs %}

{% docs zendesk_support_deel_users__authenticity_token %}
true if user uses token to access zendesk
{% enddocs %}

{% docs zendesk_support_deel_users__chat_only %}
Whether or not the user is a chat-only agent
{% enddocs %}

{% docs zendesk_support_deel_users__created_at %}
The time the user was created
{% enddocs %}

{% docs zendesk_support_deel_users__custom_role_id %}
A custom role if the user is an agent on the Enterprise plan or above
{% enddocs %}

{% docs zendesk_support_deel_users__details%}
Any details you want to store about the user, such as an address
{% enddocs %}

{% docs zendesk_support_deel_users__email %}
The user's primary email address. *Writeable on create only. On update, a secondary email is added
{% enddocs %}

{% docs zendesk_support_deel_users__standarized_deel_email %}
Custom Standarization to get all agents primary email address match their deel platform email.
{% enddocs %}

{% docs zendesk_support_deel_users__external_id %}
A unique identifier from another system. The API treats the id as case sensitive. Example: "ian1" and "Ian1" are different users
{% enddocs %}

{% docs zendesk_support_deel_users__last_login_at %}
Last time the user signed in to Zendesk Support or made an API request using an API token or basic authentication
{% enddocs %}

{% docs zendesk_support_deel_users__locale %}
The user's locale. A BCP-47 compliant tag for the locale. If both "locale" and "locale_id" are present on create or update, "locale_id" is ignored and only "locale" is used.
{% enddocs %}

{% docs zendesk_support_deel_users__locale_id %}
The user's language identifier
{% enddocs %}

{% docs zendesk_support_deel_users__moderator %}
Designates whether the user has forum moderation capabilities
{% enddocs %}

{% docs zendesk_support_deel_users__notes %}
Any notes you want to store about the user
{% enddocs %}

{% docs zendesk_support_deel_users__only_private_comments %}
true if the user can only create private comments
{% enddocs %}

{% docs zendesk_support_deel_users__organization_id%}
The id of the user's organization in zendesk. If the user has more than one organization memberships, the id of the user's default organization. 
{% enddocs %}

{% docs zendesk_support_deel_users__phone %}
The user's primary phone number.
{% enddocs %}

{% docs zendesk_support_deel_users__remote_photo_url %}
A URL pointing to the user's profile picture.
{% enddocs %}

{% docs zendesk_support_deel_users__restricted_agent %}
If the agent has any restrictions; false for admins and unrestricted agents, true for other agents
{% enddocs %}

{% docs zendesk_support_deel_users__role %}
The user's role. Possible values are "end-user", "agent", or "admin"
{% enddocs %}

{% docs zendesk_support_deel_users__shared %}
If the user is shared from a different Zendesk Support instance. Ticket sharing accounts only
{% enddocs %}

{% docs zendesk_support_deel_users__shared_agent %}
If the user is a shared agent from a different Zendesk Support instance. Ticket sharing accounts only
{% enddocs %}

{% docs zendesk_support_deel_users__suspended %}
If the agent is suspended. Tickets from suspended users are also suspended, and these users cannot sign in to the end user portal
{% enddocs %}

{% docs zendesk_support_deel_users__signature %}
The user's signature. Only agents and admins can have signatures
{% enddocs %}

{% docs zendesk_support_deel_users__ticket_restriction%}
Specifies which tickets the user has access to. Possible values are: "organization", "groups", "assigned", "requested", null
{% enddocs %}

{% docs zendesk_support_deel_users__time_zone%}
The user's time zone
{% enddocs %}

{% docs zendesk_support_deel_users__iana_time_zone%}
The time zone for the user
{% enddocs %}

{% docs zendesk_support_deel_users__two_factor_auth_enabled%}
If two factor authentication is enabled
{% enddocs %}

{% docs zendesk_support_deel_users__updated_at%}
The time the user was last updated
{% enddocs %}

{% docs zendesk_support_deel_users__url%}
The user's API url
{% enddocs %}

{% docs zendesk_support_deel_users__verified%}
Any of the user's identities is verified.
{% enddocs %}

--------- CUSTOM DIMENSIONS ---------

{% docs zendesk_support_deel_users__user_age%}
Time in Months since user has been created. Used to see agents seniority
{% enddocs %}

{% docs zendesk_support_deel_users__support_team_lead%}
Agents current support team lead assigned.
{% enddocs %}

{% docs zendesk_support_deel_users__pod_affiliation%}
Agents current support POD assigned.
{% enddocs %}

{% docs zendesk_support_deel_users__agent_cohort%}
Timestamp for agents starting day and assigned them to an specific cohort.
{% enddocs %}

{% docs zendesk_support_deel_users__agent_cohort_starting_flag%}
Agents official starting day after 3 weeks of onboarding. This flag is to considered only tickets they handled once they officially finished their onboarding
{% enddocs %}






# stg_api_zendesk_support_deel__all_metric_events

{% docs api_zendesk_support_deel_all_metric_events__metric_event_id %}
Automatically assigned when the record is created
{% enddocs %}

{% docs api_zendesk_support_deel_all_metric_events__instance_id %}
The instance of the metric associated with the event.
{% enddocs %}

{% docs api_zendesk_support_deel_all_metric_events__event_type %}
The type of the metric event. See Ticket metric event types reference. Allowed values are "activate", "pause", "fulfill", "apply_sla", "breach", "update_status", or "measure".
{% enddocs %}

{% docs api_zendesk_support_deel_all_metric_events__event_time %}
The time the event occurred
{% enddocs %}

{% docs api_zendesk_support_deel_all_metric_events__deleted %}
Available if type is "breach". In general, you can ignore any breach event when deleted is true.
{% enddocs %}

{% docs api_zendesk_support_deel_all_metric_events__status %}
Available if type is "update_status". Minutes since the metric has been open.
{% enddocs %}

{% docs api_zendesk_support_deel_all_metric_events__sla %}
Available if type is "apply_sla". The SLA policy and target being enforced on the ticket and metric in question, if any.
{% enddocs %}









# stg_api_zendesk_support_deel__ticket_audit

{% docs api_zendesk_support_deel__ticket_audit__audit_id %}
Automatically assigned when creating audits
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit__author_id %}
The user who created the audit
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit__created_at %}
The time the audit was created
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit__audit_key %}
Surrogate key automatically assigned when creating audits
{% enddocs %}






# stg_api_zendesk_support_deel__ticket_audit_event_history

{% docs api_zendesk_support_deel__ticket_audit_event_history__event_id %}
Automatically assigned when creating event for this audit
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__chat_id %}
Automatically assigned when creating chat for this event
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__message_id %}
Automatically assigned when creating message for this chat
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__chat_index %}
Index for Chat order
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__parent_message_id %}
Automatically assigned when message comes from a conversation
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__visitor_id %}
The user who visits
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__actor_id %}
Zendesk user id
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__external_message_id %}
External id for messages
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__support_attachment_id %}
Automatically assigned when attaching something
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__actor_name %}
User Name
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__actor_type %}
User Type
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__event_type %}
Event Type
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__status_ts %}
Event Status in audit
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__reason %}
Reason for event
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__status %}
Status of audit event history
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__type %}
Type of event
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__original_message_type %}
Type of Message
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__message %}
Message Body
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__original_message %}
message original format
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__is_history_context %}
Boolean to flag if is history context
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__mime_type %}
Type of mime
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__tags %}
Tags in the event
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__size %}
Size Details
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__options %}
Options details
{% enddocs %}


{% docs api_zendesk_support_deel__ticket_audit_event_history__support_upload_token %}
Token identifier
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__message_source %}
Source of message
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__url %}
url coming from API
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__filename %}
Filename Details
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__updated_at %}
The time the audit was updated
{% enddocs %}

{% docs api_zendesk_support_deel__ticket_audit_event_history__audit_history_key %}
Surrogate key automatically assigned when creating audits events
{% enddocs %}








# stg_zendesk_support_deel__tickets.sql

{% docs zendesk_support_deel_tickets__ticket_id %} 
Primary key. Automatically assigned when the ticket is created
{% enddocs %}

{% docs zendesk_support_deel_tickets__allow_channelback %} 
Is false if channelback is disabled, true otherwise. Only applicable for channels framework ticket
{% enddocs %}

{% docs zendesk_support_deel_tickets__assignee_id %} 
The agent currently assigned to the ticket
{% enddocs %}

{% docs zendesk_support_deel_tickets__brand_id %} 
Enterprise only. The id of the brand this ticket is associated with
{% enddocs %}

{% docs zendesk_support_deel_tickets__created_at %} 
When this record was created
{% enddocs %}

{% docs zendesk_support_deel_tickets__description %} 
Read-only first comment on the ticket. When creating a ticket, use comment to set the description.
{% enddocs %}

{% docs zendesk_support_deel_tickets__due_at %} 
If this is a ticket of type "task" it has a due date. Due date format uses ISO 8601 format.
{% enddocs %}

{% docs zendesk_support_deel_tickets__external_id %} 
An id you can use to link Zendesk Support tickets to local records
{% enddocs %}
 
{% docs zendesk_support_deel_tickets__forum_topic_id %} 
The topic in the Zendesk Web portal this ticket originated from, if any. The Web portal is deprecated
{% enddocs %}

{% docs zendesk_support_deel_tickets__group_id %} 
The group this ticket is assigned to
{% enddocs %}

{% docs zendesk_support_deel_tickets__has_incidents %} 
Is true if a ticket is a problem type and has one or more incidents linked to it. Otherwise, the value is false.
{% enddocs %}

{% docs zendesk_support_deel_tickets__is_public %} 
Is true if any comments are public, false otherwise
{% enddocs %}

{% docs zendesk_support_deel_tickets__updated_at %} 
When this record last got updated
{% enddocs %}

{% docs zendesk_support_deel_tickets__organization_id %} 
The organization of the requester. You can only specify the ID of an organization associated with the requester.
{% enddocs %}

{% docs zendesk_support_deel_tickets__admin_org_id %} 
Customfield that gets from ADMIN the requesters' organization ID.
{% enddocs %}

{% docs zendesk_support_deel_tickets__priority %} 
The urgency with which the ticket should be addressed. Allowed values are "urgent", "high", "normal", or "low".
{% enddocs %}

{% docs zendesk_support_deel_tickets__problem_id %} 
For tickets of type "incident", the ID of the problem the incident is linked to
{% enddocs %}
          
{% docs zendesk_support_deel_tickets__recipient %} 
The original recipient e-mail address of the ticket. Notification emails for the ticket are sent from this address
{% enddocs %}
          
{% docs zendesk_support_deel_tickets__requester_id %} 
The user who requested this ticket
{% enddocs %}

{% docs zendesk_support_deel_tickets__status %} 
The state of the ticket. Allowed values are "new", "open", "pending", "hold", "solved", or "closed".
{% enddocs %}

{% docs zendesk_support_deel_tickets__subject %} 
The value of the subject field for this ticket
{% enddocs %}

{% docs zendesk_support_deel_tickets__submitter_id %} 
The user who submitted the ticket. The submitter always becomes the author of the first comment on the ticket
{% enddocs %}

{% docs zendesk_support_deel_tickets__ticket_form_id %} 
Enterprise only. The id of the ticket form to render for the ticket
{% enddocs %}

{% docs zendesk_support_deel_tickets__type %} 
The type of this ticket. Allowed values are "problem", "incident", "question", or "task".
{% enddocs %}

{% docs zendesk_support_deel_tickets__url %} 
The API url of this ticket
{% enddocs %}

{% docs zendesk_support_deel_tickets__via_channel %} 
Channel the enduser used to contact us:
1.api
2.chat
3.email
4.instagram_dm
5.mobile
6.native_messaging
7.sample_ticket
8.side_conversation
9.sms
10.sunshine_conversations_facebook_messenger
11.sunshine_conversations_twitter_dm
12.system
13.voice
14.web
15.whatsapp
{% enddocs %}

{% docs zendesk_support_deel_tickets__via_channel_category %} 
Channel the enduser used to contact us:
1.native_messaging: 'native_messaging', 'sunshine_conversations_api', 'chat'
2.email: 'email', 'api', 'web', 'system'
3.social_media: 'instagram_dm', 'sunshine_conversations_facebook_messenger', 'sunshine_conversations_twitter_dm', 'whatsapp'
4.voice: voice
5.mobile: 'sms', 'mobile'
6.internal: 'side_conversation', 'sample_ticket'
7.Other: not included in any previous category
{% enddocs %}

{% docs zendesk_support_deel_tickets__via_source_from_id %} 
Link to source
{% enddocs %}

{% docs zendesk_support_deel_tickets__via_source_from_title %} 
Source from detail - not currently used in our organization
{% enddocs %}

{% docs zendesk_support_deel_tickets__via_source_rel %} 
Relationship to source:
1.follow_up
2.ticket_sharing
3.inbound
4.web_widget
5.outbound
6.voicemail
7.help_center
8.mobile
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_root_cause_employee_experience_ %} 
Custom root cause tag for employee experience
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_root_cause_support %} 
Custom root cause tag for Customer Support
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_role %} 
Custom tag to identify users' profile from admin
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_jira_active_ %} 
If ticket is linked to a JIRA Issue is true. 
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_issue_type %} 
Detail about type of issue (question, task,  problem, n/a) 
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_manual_kyc_root_cause %} 
Shows the manually inserted kyc root cause 
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_country %} 
Shows the country linked to the requester
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_new_kyc_request_root_cause %} 
Shows the new kyc root cause
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_sunshine_user_id %} 
Unique identifier for Zendesk Sunshine user
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_sunshine_conversation_id %} 
Unique identifier for Zendesk Sunshine conversation
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_employee_country %} 
Shows the country linked to the employee raising the ticket. Field for HRX
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_support_internal_help_request_type %} 
Shows the internal help request type:
1.escalation
2.reassignment_request
3.takeover
4.fast_lane
5.assistance_request
{% enddocs %}

{% docs zendesk_support_deel_tickets__opening_team_identity %} 
Shows the team who opened the ticket:
1.finance
2.fincrime
3.onboarding
4.operations
5.other_team
6.product
7.sales
{% enddocs %}
          
{% docs zendesk_support_deel_tickets__custom_what_is_your_request_or_inquiry_related_to_ %} 
Shows the inquiry type
{% enddocs %}

{% docs zendesk_support_deel_tickets__what_is_the_target_pod %} 
Custom Field named 'What is the Target POD?'. Indicates agent requested to transfer the ticket to this POD
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_why_did_the_user_reach_out %} 
Shows the user reason to reach out:
1.client_preferred_to_connect_with_me
2.bad_experience_with_support
3.i_need_support
4.irregular_urgent_matter
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_ex_escalated_ticket %} 
Shows the ex escalated side ticket id
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_ticket_escalated_from %} 
Shows the previous ticket id that originated the escalation
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_fin_crime_escalated_ticket %} 
Shows the fincrime escalated side ticket id
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_payroll_escalated_ticket %} 
Shows the payroll escalated side ticket id
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_legal_escalated_ticket %} 
Shows the legal escalated side ticket id
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_mobility_escalated_ticket %} 
Shows the moblity escalated side ticket id
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_global_payroll_escalated_ticket %} 
Shows the global payroll escalated side ticket id
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_side_ticket_id %} 
Shows the escalated side ticket id
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_escalator_id %} 
Shows the user id of the agent who escalated the ticket
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_domain %} 
Shows the domain associated to the root cause
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_product_team %} 
Shows the Product team associated to the root cause & domain
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_internal_help_reason %} 
Shows the reason for asking internal help
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_agent_owning_csat_id %} 
Agent_id receiving the CSAT
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_agent_owning_csat %} 
Agent receiving the CSAT
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_csat_reason %} 
CSAT feedback
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_agent_resolution %} 
CSAT resolution feedback
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_other_feedback %} 
CSAT other feedback
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_agent_csat_followup %} 
CSAT followup feedback
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_agent_csat_score %} 
CSAT Score
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_deel_cs_csat_score %} 
CSAT internal score
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_agent_empathy_score %} 
CSAT empathy score
{% enddocs %}

{% docs zendesk_support_deel_tickets__csat_answer1 %} 
Captures the CSAT first answer related to the main driver for the score.
{% enddocs %}

{% docs zendesk_support_deel_tickets__csat_answer2 %} 
Captures the CSAT second answer related to the main driver for the score.
{% enddocs %}

{% docs zendesk_support_deel_tickets__csat_additional_feedback %} 
CSAT freetext additional feedback.
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_manager_involved %} 
HRX Form to flag if Manager was Involved
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_why_sla_missed_ %} 
Indicate reason why sla was missed
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_how_easy_difficult_was_this_to_handle_ %} 
Indicate agent input of ticket difficulty
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_agent_feedback %} 
Agents input on an internal process question
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_is_there_a_relevant_open_deel_article_ %} 
Agent input if there is any OpenDeel article related to the request 
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_is_the_relevant_information_available_in_open_deel %} 
Agent input if there is any OpenDeel article with the relevant information related to the request 
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_would_you_suggest_adding_it_in_open_deel %} 
Agent input if there is any OpenDeel article with the relevant information related to the request 
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_link_to_open_deel_article_used %} 
Link to OpenDeel article used
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_was_screen_sharing_used_ %} 
Agent input if screenshare was used with customer 
{% enddocs %}

{% docs zendesk_support_deel_tickets__custom_destination_country_ %} 
Destination country for mobility team
{% enddocs %}

{% docs zendesk_support_deel_tickets__ai_sentiment%} 
AI assigns a sentiment to the customer messages in the conversation
{% enddocs %}

{% docs zendesk_support_deel_tickets__ai_sentiment_reasoning%} 
AI assigns a reason for the sentiment it assigned to the customer messages in the conversation
{% enddocs %}

{% docs zendesk_support_deel_tickets__ai_summary%} 
AI summary of the overall ticket.
{% enddocs %}

{% docs zendesk_support_deel_tickets__reason_for_fast_lane%} 
Custom Reason to request Support Fast Lane help
{% enddocs %}

{% docs zendesk_support_deel_tickets__proactive_call_rejection_reason%} 
Custom Field to explain the reason for rejecting the proactive call
{% enddocs %}

{% docs zendesk_support_deel_tickets__proactive_call_rejection_reason_other%} 
Custom Field to explain the reason for rejecting the proactive call when choosing "Other"
{% enddocs %}

{% docs zendesk_support_deel_tickets__ai_sentiment_comment_count%} 
Number of customer Comments the AI analyzed to assign a Sentiment to the conversation. 
{% enddocs %}

{% docs zendesk_support_deel_tickets__vensure_issue_reporter_name_and_department%} 
Vensure Form Customfield to identify Reporter & Department
{% enddocs %}

{% docs zendesk_support_deel_tickets__vensure_escalation_topic%} 
Vensure Form Customfield to identify escalation topic
{% enddocs %}

{% docs zendesk_support_deel_tickets__vensure_issue_urgency%} 
Vensure Form Customfield to identify issue urgency
{% enddocs %}