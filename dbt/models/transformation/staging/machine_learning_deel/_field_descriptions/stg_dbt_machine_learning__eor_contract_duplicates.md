# stg_dbt_machine_learning__eor_contract_duplicates

{% docs stg_dbt_machine_learning__eor_contract_duplicates__contract_id %}
Contract ID of contract
{% enddocs %}

{% docs stg_dbt_machine_learning__eor_contract_duplicates__duplicate_original_eor_contract_id %}
If the contract is a duplicate, this is the EOR Contract ID of the "Real" EOR contract that this contract was a duplicate of
{% enddocs %}

{% docs stg_dbt_machine_learning__eor_contract_duplicates__eor_contract_id %}
EOR Contract ID of contract
{% enddocs %}

{% docs stg_dbt_machine_learning__eor_contract_duplicates__organization_id %}
Organization ID of contract
{% enddocs %}

{% docs stg_dbt_machine_learning__eor_contract_duplicates__is_duplicate %}
Boolean indicating whether or not the EOR contract is a duplicated quote
{% enddocs %}

{% docs stg_dbt_machine_learning__eor_contract_duplicates__is_or_has_duplicates %}
Boolean indicating whether or not the EOR contract is a duplicated quote OR has duplicated quotes
{% enddocs %}

{% docs stg_dbt_machine_learning__eor_contract_duplicates__sow_employee_legal_name %}
Employee legal name; one of the data points used to identify duplicates
{% enddocs %}

{% docs stg_dbt_machine_learning__eor_contract_duplicates__sow_employee_legal_name_clean %}
Clean Employee legal name; one of the data points used to identify duplicates
{% enddocs %}

{% docs stg_dbt_machine_learning__eor_contract_duplicates__sow_job_title %}
Employee Job Title; one of the data points used to identify duplicates
{% enddocs %}

{% docs stg_dbt_machine_learning__eor_contract_duplicates__sow_job_title_clean %}
Clean Employee Job Title; one of the data points used to identify duplicates
{% enddocs %}

{% docs stg_dbt_machine_learning__eor_contract_duplicates__worker_email %}
Worker Email; one of the data points used to identify duplicates
{% enddocs %}

{% docs stg_dbt_machine_learning__eor_contract_duplicates__created_at %}
Creation date of contract
{% enddocs %}

{% docs stg_dbt_machine_learning__eor_contract_duplicates__deel_countersign_ea_at %}
Timestamp when EOR contract EA was countersigned by Deel. If this exists, contract is not considered as a duplicate.
{% enddocs %}

{% docs stg_dbt_machine_learning__eor_contract_duplicates__saved_at %}
Timestamp when results were saved.
{% enddocs %}
