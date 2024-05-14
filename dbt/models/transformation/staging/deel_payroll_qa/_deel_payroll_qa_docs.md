# stg_deel_payroll_qa__flags

{% docs deel_payroll_qa_flags__flag_id %}
The table PK. Identify the flag
{% enddocs %}

{% docs deel_payroll_qa_flags__public_id %}
TBD
{% enddocs %}

{% docs deel_payroll_qa_flags__legal_entity_id %}
The entity of the contract
{% enddocs %}

{% docs deel_payroll_qa_flags__payroll_event_id %}
The payroll event of the contract
{% enddocs %}

{% docs deel_payroll_qa_flags__runs_id %}
TBD
{% enddocs %}

{% docs deel_payroll_qa_flags__eor_id %}
EOR ID of the contract
{% enddocs %}

{% docs deel_payroll_qa_flags__icp_id %}
ICP ID of the contract
{% enddocs %}

{% docs deel_payroll_qa_flags__contract_oid %}
ID of the contract
{% enddocs %}

{% docs deel_payroll_qa_flags__country %}
Country of the contract
{% enddocs %}

{% docs deel_payroll_qa_flags__flag_description %}
The description of the created QA flag
{% enddocs %}

{% docs deel_payroll_qa_flags__contract_type %}
The type of contract 
{% enddocs %}

{% docs deel_payroll_qa_flags__flag_type %}
Type of the flag
{% enddocs %}

{% docs deel_payroll_qa_flags__qa_type %}
TBD
{% enddocs %}

{% docs deel_payroll_qa_flags__employee_name %}
The name of employee for the contract
{% enddocs %}

{% docs deel_payroll_qa_flags__target %}
The target team for the QA
{% enddocs %}

{% docs deel_payroll_qa_flags__aggregator_alias %}
TBD
{% enddocs %}

{% docs deel_payroll_qa_flags__legal_entity_name %}
The entity name of contract
{% enddocs %}

{% docs deel_payroll_qa_flags__flag_status %}
The status of the QA flag. Could be PENDING, SOLVED or OVERRULED
{% enddocs %}

{% docs deel_payroll_qa_flags__lock_date %}
TBD
{% enddocs %}

{% docs deel_payroll_qa_flags__created_at %}
The date when the flag was created
{% enddocs %}

{% docs deel_payroll_qa_flags__updated_at %}
The last time the flag was updated
{% enddocs %}

{% docs deel_payroll_qa_flags__deleted_at %}
The date on which the flag was deleted, if any
{% enddocs %}

# stg_deel_payroll_qa__flags_changelog

{% docs stg_deel_payroll_qa__flags_changelog__flag_changelog_id %}
Table PK. Identifier of the flag changelog record
{% enddocs %}

{% docs stg_deel_payroll_qa__flags_changelog__flag_id %}
FK for payroll_qa.flag database. Identify the flags
{% enddocs %}

{% docs stg_deel_payroll_qa__flags_changelog__public_id %}
Flag changelog public ID
{% enddocs %}

{% docs stg_deel_payroll_qa__flags_changelog__user_id %}
User ID that performed the action in the payroll flag qa
{% enddocs %}

{% docs stg_deel_payroll_qa__flags_changelog__action %}
Action taken by user ID for payroll flag qa
{% enddocs %}

{% docs stg_deel_payroll_qa__flags_changelog__is_external %}
""
{% enddocs %}

{% docs stg_deel_payroll_qa__flags_changelog__message %}
Comment added by the user when changing the flag status. Used by the PRM to add a note when the flag status is changed to overruled
{% enddocs %}

{% docs stg_deel_payroll_qa__flags_changelog__user_name %}
Name of user that performed the action in the payroll flag qa
{% enddocs %}

{% docs stg_deel_payroll_qa__flags_changelog__created_at %}
Date when the flag changelog record was created
{% enddocs %}

{% docs stg_deel_payroll_qa__flags_changelog__updated_at %}
Date when the flag changelog record was last updated
{% enddocs %}