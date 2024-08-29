
# Benefit Enrollment History

{% docs fact_ba_benefit_enrollment_history__ba_benefit_provider_id %}
Benefit Provider ID
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__ba_contract_benefit_id %}
ID of the specific benefit
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__contract_id %}
Contract ID
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__contract_oid %}
Contract OID
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__benefit_provider_name %}
Benefit Provider Name
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__benefit_type %}
Type of benefit
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__contract_type %}
Type of contract
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__country %}
Country of contract
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__currency %}
Currency of contract
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__employee_period_contribution %}
Total contribution by employee + client for the period. 
Note: The column name is a misnomer, as this includes both employee and client contributions. 
Column name is kept as "employee" to remain consistent with existing Benefits data on Prod.
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__client_total_contribution %}
Total contribution by client for the period.
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__month %}
Month of the data snapshot
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__premium_percent %}
Percentage of premium that Deel keeps as revenue
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__revenue_share_amount %}
Deel's revenue share, calculated as total_period_contribution * premium_percent
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__revenue_share_amount_usd %}
Deel's revenue share converted to USD, calculated as calculated as total_period_contribution_usd * premium_percent
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__status %}
Benefit enrollment status. Logic is slightly modified from other benefits data in order to account for snapshot behavior
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__total_period_contribution %}
Total contribution by employee + client for the period. This is the actual amount expected to be paid by the 
employee + client in the currency of the contract
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__total_period_contribution_usd %}
total_period_contribution converted to USD
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__unique_key %}
Unique key for the specific Benefit on the specific Month
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__is_offered %}
Indicates if the benefit was offered by the client to the employee
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__is_active %}
Indicates if the contract was active on the specified month
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__contract_end_at %}
End date of the contract
{% enddocs %}

{% docs fact_ba_benefit_enrollment_history__estimated_enrolled_at %}
Estimated enrollment date of the benefit. 
Obtained by getting the datetime of the first snapshot in which the benefit was enrolled.
{% enddocs %}

=======
