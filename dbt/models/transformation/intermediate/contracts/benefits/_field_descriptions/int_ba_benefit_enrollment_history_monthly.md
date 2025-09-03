# int_ba_benefit_enrollment_history_monthly

{% docs int_ba_benefit_enrollment_history_monthly__ba_benefit_provider_id %}
Benefit Provider ID
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__ba_contract_benefit_id %}
ID of the specific benefit
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__contract_id %}
Contract ID
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__contract_oid %}
Contract OID
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__benefit_provider_name %}
Benefit Provider Name
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__benefit_type %}
Type of benefit
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__contract_type %}
Type of contract
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__country %}
Country of contract
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__currency %}
Currency of contract
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__employee_period_contribution %}
Total contribution by employee + client for the period. 
Note: The column name is a misnomer, as this includes both employee and client contributions. 
Column name is kept as "employee" to remain consistent with existing Benefits data on Prod.
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__client_total_contribution %}
Total contribution by client for the period.
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__month %}
Month of the data snapshot
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__premium_percent %}
Percentage of premium that Deel keeps as revenue
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__revenue_share_amount %}
Deel's revenue share, calculated as total_period_contribution * premium_percent
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__revenue_share_amount_usd %}
Deel's revenue share converted to USD, calculated as calculated as total_period_contribution_usd * premium_percent
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__status %}
Benefit enrollment status. Logic is slightly modified from other benefits data in order to account for snapshot behavior
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__total_period_contribution %}
Total contribution by employee + client for the period. This is the actual amount expected to be paid by the 
employee + client in the currency of the contract
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__total_period_contribution_usd %}
total_period_contribution converted to USD
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__unique_key %}
Unique key for the specific Benefit on the specific Month
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__is_offered %}
Indicates if the benefit was offered by the client to the employee
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__is_active %}
Indicates if the contract was active on the specified month
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__is_ben_admin %}
Flag indicating if the benefit provider is administered by Deel in BenAdmin
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__contract_end_at %}
End date of the contract
{% enddocs %}

{% docs int_ba_benefit_enrollment_history_monthly__estimated_enrolled_at %}
Estimated enrollment date of the benefit. 
Obtained by getting the datetime of the first snapshot in which the benefit was enrolled.
{% enddocs %}
