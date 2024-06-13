# stg_deel_mobility__applications

{% docs stg_deel_mobility__applications__agent_id %}
"Agent identifier, a foreign key from Agent model"
{% enddocs %}

{% docs stg_deel_mobility__applications__jira_issue_id %}
"Id of the jira issue for this visa application"
{% enddocs %}

{% docs stg_deel_mobility__applications__visa_application_id %}
"Id of the application"
{% enddocs %}

{% docs stg_deel_mobility__applications__visa_immigration_assessment_id %}
"Visa Immigration assessment identifier, a foreign key from VisaImmigrationAssessment"
{% enddocs %}

{% docs stg_deel_mobility__applications__visa_type_id %}
"VisaType identifier, a foreign key from VisaType model"
{% enddocs %}

{% docs stg_deel_mobility__applications__is_active %}
"Boolean that indicates if the application is active"
{% enddocs %}

{% docs stg_deel_mobility__applications__jira_issue_url %}
"Link of the jira issue for this visa application"
{% enddocs %}

{% docs stg_deel_mobility__applications__status %}
"Status of the application"
{% enddocs %}

{% docs stg_deel_mobility__applications__created_at %}
"Timestamp for when the application was created"
{% enddocs %}

{% docs stg_deel_mobility__applications__expected_completion_date %}
"estimated completion date of the current application status"
{% enddocs %}

{% docs stg_deel_mobility__applications__updated_at %}
"Timestamp for when the application was last updated"
{% enddocs %}

{% docs stg_deel_mobility__applications___fivetran_deleted %}
""
{% enddocs %}

{% docs stg_deel_mobility__applications___fivetran_synced %}
""
{% enddocs %}

 # stg_deel_mobility__cases

{% docs stg_deel_mobility__cases__case_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__cases__organization_id %}
Unique ID for the organization that is requesting the case
{% enddocs %}

{% docs stg_deel_mobility__cases__country %}
Alpha 2 code for the country for which the case is requested
{% enddocs %}

{% docs stg_deel_mobility__cases__status %}
Current status of the case
{% enddocs %}

{% docs stg_deel_mobility__cases__new_case_id %}
Id of the new case created in replacement of current case
{% enddocs %}

{% docs stg_deel_mobility__cases__updated_by_id %}
Id of the user who last updated the case
{% enddocs %}

{% docs stg_deel_mobility__cases__closure_note %}
Detailed reason for closing the case
{% enddocs %}

{% docs stg_deel_mobility__cases__closure_reason_type %}
Reason for closing the case grouped by type
{% enddocs %}

{% docs stg_deel_mobility__cases__is_onboarding %}
If the case was created during onboarding
{% enddocs %}

{% docs stg_deel_mobility__cases__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__cases__updated_at %}
timestamp for record last updated time
{% enddocs %}

{% docs stg_deel_mobility__cases__closed_at %}
timestamp for record closure
{% enddocs %}

{% docs stg_deel_mobility__cases__expected_completion_date %}
Date the case is expected to be completed at
{% enddocs %}

{% docs stg_deel_mobility__cases___fivetran_synced %}
""
{% enddocs %}