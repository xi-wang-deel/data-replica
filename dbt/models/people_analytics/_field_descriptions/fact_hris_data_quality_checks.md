# fact_hris_data_quality_checks

{% docs fact_hris_data_quality_checks__unique_key %}
Surrogate key of hris_profile_id, contract_oid and data_check_name fields. 
{% enddocs %}

{% docs fact_hris_data_quality_checks__hris_profile_id %}
The profile id of a worker on Deel HRIS.
{% enddocs %}

{% docs fact_hris_data_quality_checks__contract_oid %}
The contract oid.
{% enddocs %}

{% docs fact_hris_data_quality_checks__contract_type_main %}
The main type of the contract, one of these values ('ic', 'gp', 'eor', 'hris', 'cmod')
{% enddocs %}

{% docs fact_hris_data_quality_checks__data_check_name %}
Standardized name of the quality check. It is the concatenation of the column being checked and '_check' on end
{% enddocs %}

{% docs fact_hris_data_quality_checks__ssot_value %}
The value on the SSOT Spreadsheet source of the column being checked
{% enddocs %}

{% docs fact_hris_data_quality_checks__hris_value %}
The value on the Deel HRIS source of the column being checked
{% enddocs %}

{% docs fact_hris_data_quality_checks__acquired_org %}
It identifies the company that Deel bought and the contract originally refers to.
{% enddocs %}

The Acquired Org column just identifies which company Deel bought for a person that was part of the company when we bought it.  You and I won't have one, since we didn't come in through an acquisition.

{% docs fact_hris_data_quality_checks__hris_start_date %}
The start date related to the contract on Deel HRIS.
{% enddocs %}

{% docs fact_hris_data_quality_checks__ssot_is_null %}
Boolean indicating if the value on the SSOT Spreadsheet source is null
{% enddocs %}

{% docs fact_hris_data_quality_checks__hris_is_null %}
Boolean indicating if the value on the Deel HRIS source is null
{% enddocs %}

{% docs fact_hris_data_quality_checks__checked_at %}
The minimum value between Deel HRIS table build time and SSOT Spreadsheet last refresh
{% enddocs %}

