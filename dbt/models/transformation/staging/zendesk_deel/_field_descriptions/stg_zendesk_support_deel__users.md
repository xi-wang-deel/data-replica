# stg_zendesk_support_deel__users

## IDs

{% docs stg_zendesk_support_deel__users__user_id %}
Primary Key Automatically assigned when the user is created
{% enddocs %}

{% docs stg_zendesk_support_deel__users__custom_role_id %}
A custom role if the user is an agent on the Enterprise plan or above
{% enddocs %}

{% docs stg_zendesk_support_deel__users__external_id %}
A unique identifier from another system. The API treats the id as case sensitive. Example: "ian1" and "Ian1" are different users
{% enddocs %}

{% docs stg_zendesk_support_deel__users__locale_id %}
The user's language identifier
{% enddocs %}

{% docs stg_zendesk_support_deel__users__organization_id %}
The id of the user's organization in zendesk. If the user has more than one organization memberships, the id of the user's default organization.
{% enddocs %}

{% docs stg_zendesk_support_deel__users__slack_user_id %}
Unique ID of the slack user (custom field)
{% enddocs %}

## Strings

{% docs stg_zendesk_support_deel__users__name %}
The user's name
{% enddocs %}

{% docs stg_zendesk_support_deel__users__alias %}
An alias displayed to end users
{% enddocs %}

{% docs stg_zendesk_support_deel__users__authenticity_token %}
true if user uses token to access zendesk
{% enddocs %}

{% docs stg_zendesk_support_deel__users__details %}
Any details you want to store about the user, such as an address
{% enddocs %}

{% docs stg_zendesk_support_deel__users__email %}
The user's primary email address. *Writeable on create only. On update, a secondary email is added
{% enddocs %}

{% docs stg_zendesk_support_deel__users__standarized_deel_email %}
Standardized Deel email address
{% enddocs %}

{% docs stg_zendesk_support_deel__users__locale %}
The user's locale. A BCP-47 compliant tag for the locale. If both "locale" and "locale_id" are present on create or update, "locale_id" is ignored and only "locale" is used.
{% enddocs %}

{% docs stg_zendesk_support_deel__users__notes %}
Any notes you want to store about the user
{% enddocs %}

{% docs stg_zendesk_support_deel__users__phone %}
The user's primary phone number.
{% enddocs %}

{% docs stg_zendesk_support_deel__users__remote_photo_url %}
A URL pointing to the user's profile picture.
{% enddocs %}

{% docs stg_zendesk_support_deel__users__role %}
The user's role. Possible values are "end-user", "agent", or "admin"
{% enddocs %}

{% docs stg_zendesk_support_deel__users__signature %}
The user's signature. Only agents and admins can have signatures
{% enddocs %}

{% docs stg_zendesk_support_deel__users__ticket_restriction %}
Specifies which tickets the user has access to. Possible values are: "organization", "groups", "assigned", "requested", null
{% enddocs %}

{% docs stg_zendesk_support_deel__users__time_zone %}
The user's time zone
{% enddocs %}

{% docs stg_zendesk_support_deel__users__iana_standard_timezone %}
Timezone of the ZD user in the format "Country/City"
{% enddocs %}

{% docs stg_zendesk_support_deel__users__iana_time_zone %}
The time zone for the user
{% enddocs %}

{% docs stg_zendesk_support_deel__users__url %}
The user's API url
{% enddocs %}

{% docs stg_zendesk_support_deel__users__support_team_lead %}
Description for Support Team Lead (custom field)
{% enddocs %}

{% docs stg_zendesk_support_deel__users__pod_affiliation %}
Description for Pod Affiliation (custom field)
{% enddocs %}

## Booleans

{% docs stg_zendesk_support_deel__users__user_age %}
Age of the user (custom field)
{% enddocs %}

{% docs stg_zendesk_support_deel__users__is_active %}
false if the user has been deleted
{% enddocs %}

{% docs stg_zendesk_support_deel__users__is_chat_only %}
Whether or not the user is a chat-only agent
{% enddocs %}

{% docs stg_zendesk_support_deel__users__is_suspended %}
If the agent is suspended. Tickets from suspended users are also suspended, and these users cannot sign in to the end user portal
{% enddocs %}

{% docs stg_zendesk_support_deel__users__is_moderator %}
Designates whether the user has forum moderation capabilities
{% enddocs %}

{% docs stg_zendesk_support_deel__users__has_only_private_comments %}
true if the user can only create private comments
{% enddocs %}

{% docs stg_zendesk_support_deel__users__is_restricted_agent %}
If the agent has any restrictions; false for admins and unrestricted agents, true for other agents
{% enddocs %}

{% docs stg_zendesk_support_deel__users__is_shared %}
If the user is shared from a different Zendesk Support instance. Ticket sharing accounts only
{% enddocs %}

{% docs stg_zendesk_support_deel__users__is_shared_agent %}
If the user is a shared agent from a different Zendesk Support instance. Ticket sharing accounts only
{% enddocs %}

{% docs stg_zendesk_support_deel__users__has_two_factor_auth_enabled %}
If two factor authentication is enabled
{% enddocs %}

{% docs stg_zendesk_support_deel__users__is_verified %}
Any of the user's identities is verified.
{% enddocs %}

{% docs stg_zendesk_support_deel__users__is_automation_user %}
Boolean to indicate if the user is one of the automation users that trigger actions in Zendesk  
System (user_id = -1)  
Deel Support (user_id = 9663047298449)  
Playlist Integration (user_id = 9673283190289)  
Deel Admin (user_id = 7751782023185)  
Zendesk integration (user_id = 387334646758)  
HelloSign (user_id = 190151025703)  
Automation for JIRA (user_id = 4957301690897)  
JIRA Admin (user_id = 384010408438)  
{% enddocs %}

## Dates

{% docs stg_zendesk_support_deel__users__agent_cohort %}
Timestamp for agents starting day and assigned them to a specific cohort.
{% enddocs %}

{% docs stg_zendesk_support_deel__users__agent_cohort_starting_flag %}
Agents official starting day after 3 weeks of onboarding. This flag is to consider only tickets they handled once they officially finished their onboarding
{% enddocs %}

## Timestamps

{% docs stg_zendesk_support_deel__users__created_at %}
The time the user was created
{% enddocs %}

{% docs stg_zendesk_support_deel__users__last_login_at %}
Last time the user signed in to Zendesk Support or made an API request using an API token or basic authentication
{% enddocs %}

{% docs stg_zendesk_support_deel__users__updated_at %}
The time the user was last updated
{% enddocs %}


