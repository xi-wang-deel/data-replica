# stg_zendesk_support_deel__users

{% docs zendesk_support_deel_users__user_id %}
Primary Key Automatically assigned when the user is created
{% enddocs %}

{% docs zendesk_support_deel_users__slack_user_id %}
Unique ID of the slack user (custom field)
{% enddocs %}

{% docs zendesk_support_deel_users__name %}
The user's name
{% enddocs %}

{% docs zendesk_support_deel_users__is_active %}
false if the user has been deleted
{% enddocs %}

{% docs zendesk_support_deel_users__alias %}
An alias displayed to end users
{% enddocs %}

{% docs zendesk_support_deel_users__authenticity_token %}
true if user uses token to access zendesk
{% enddocs %}

{% docs zendesk_support_deel_users__is_chat_only %}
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

{% docs zendesk_support_deel_users__is_moderator %}
Designates whether the user has forum moderation capabilities
{% enddocs %}

{% docs zendesk_support_deel_users__notes %}
Any notes you want to store about the user
{% enddocs %}

{% docs zendesk_support_deel_users__has_only_private_comments %}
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

{% docs zendesk_support_deel_users__is_restricted_agent %}
If the agent has any restrictions; false for admins and unrestricted agents, true for other agents
{% enddocs %}

{% docs zendesk_support_deel_users__role %}
The user's role. Possible values are "end-user", "agent", or "admin"
{% enddocs %}

{% docs zendesk_support_deel_users__is_shared %}
If the user is shared from a different Zendesk Support instance. Ticket sharing accounts only
{% enddocs %}

{% docs zendesk_support_deel_users__is_shared_agent %}
If the user is a shared agent from a different Zendesk Support instance. Ticket sharing accounts only
{% enddocs %}

{% docs zendesk_support_deel_users__is_suspended %}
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

{% docs zendesk_support_deel_users__has_two_factor_auth_enabled%}
If two factor authentication is enabled
{% enddocs %}

{% docs zendesk_support_deel_users__updated_at%}
The time the user was last updated
{% enddocs %}

{% docs zendesk_support_deel_users__url%}
The user's API url
{% enddocs %}

{% docs zendesk_support_deel_users__is_verified%}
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

{% docs zendesk_support_deel_users__iana_standard_timezone %}
Timezone of the ZD user in the format "Country/City"
{% enddocs %}

{% docs zendesk_support_deel_users__is_automation_user %}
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