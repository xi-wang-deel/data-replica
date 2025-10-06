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

{% docs fact_hris_data_quality_checks__worker_id %}
The ID of the worker, referred on HRIS model
{% enddocs %}

{% docs fact_hris_data_quality_checks__ssot_email %}
The email of the worker on SSOT spreadsheet
{% enddocs %}

{% docs fact_hris_data_quality_checks__hris_email %}
The email of the worker on HRIS model
{% enddocs %}

{% docs fact_hris_data_quality_checks__is_ssot_null %}
Boolean indicating if the entry in SSOT is null
{% enddocs %}

{% docs fact_hris_data_quality_checks__is_hris_null %}
Boolean indicating if the entry in HRIS is null
{% enddocs %}

{% docs fact_hris_data_quality_checks__is_unique_null %}
Boolean indicating if there is an exclusive null entry between SSOT and HRIS
{% enddocs %}

{% docs fact_hris_data_quality_checks__is_entry_equal %}
Boolean indicating if the entries in both SSOT and HRIS are equal. It doesn't evaluate if the entry is wrong or not
{% enddocs %}

{% docs fact_hris_data_quality_checks__is_entry_wrong %}
Boolean indicating if the entry is wrong accordingly with the conditions written for said column
{% enddocs %}

{% docs fact_hris_data_quality_checks__is_column_nullable %}
Boolean indicating if the entry for that column can be null, i.e. a null entry will not necessarily set the entry as wrong
{% enddocs %}

{% docs fact_hris_data_quality_checks__column_name %}
Name of the column being checked. The name will be referring to the SSOT spreadsheet column name
{% enddocs %}

{% docs fact_hris_data_quality_checks__hris_count %}
The count of non-null values in HRIS for the column being checked 
{% enddocs %}

{% docs fact_hris_data_quality_checks__hris_null_count %}
The count of null values in HRIS for the column being checked
{% enddocs %}

{% docs fact_hris_data_quality_checks__ssot_count %}
The count of non-null values in SSOT for the column being checked 
{% enddocs %}

{% docs fact_hris_data_quality_checks__ssot_null_count %}
The count of null values in SSOT for the column being checked
{% enddocs %}

{% docs fact_hris_data_quality_checks__matching_entry_count %}
The total number of matching (equal) entries for the column being checked
{% enddocs %}

{% docs fact_hris_data_quality_checks__unmatching_entry_count %}
The total number of unmatching (not equal) entries for the column being checked
{% enddocs %}

{% docs fact_hris_data_quality_checks__correct_data_count %}
The total number of correct (accordingly to the conditions written for the column) entries for the column being checked
{% enddocs %}

{% docs fact_hris_data_quality_checks__wrong_data_count %}
The total number of wrong (accordingly to the conditions written for the column) entries for the column being checked
{% enddocs %}

{% docs fact_hris_data_quality_checks__correct_data_pct %}
The percentage of correct data divided by total data
{% enddocs %}

{% docs fact_hris_data_quality_checks__matching_data_pct %}
The percentage of matching data divided by total data
{% enddocs %}

