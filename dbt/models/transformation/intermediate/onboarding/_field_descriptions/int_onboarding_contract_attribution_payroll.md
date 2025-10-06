# int_onboarding_contract_attribution_payroll

{% docs int_onboarding_contract_attribution_payroll__attributed_opportunity_id %}
Opportunity ID attributed to the contract. Attribution is done via success plan - by default, the opportunity associated with the success plan gets attributed to the contract.
{% enddocs %}

{% docs int_onboarding_contract_attribution_payroll__attributed_success_plan_id %}
Success Plan ID attributed to the contract. In order for attribution to happen:
* The contract and the success plan must belong to the same Organization ID
* The contract and the success plan must match on Primary Product Code
* The contract and the success plan must match on Legal Entity ID or Country
* The Contract Attribution Date must fall on / before the success plan's Attribution Window End
{% enddocs %}

{% docs int_onboarding_contract_attribution_payroll__attribution_strength %}
This field is irrelevant for Payroll contract attribution and was only added to match the table structure for Core contract attribution before unioning - all records default to High Strength.
{% enddocs %}

{% docs int_onboarding_contract_attribution_payroll__is_strong_attribution %}
This field is irrelevant for Payroll contract attribution and was only added to match the table structure for Core contract attribution before unioning - all records default to TRUE.
{% enddocs %}

{% docs int_onboarding_contract_attribution_payroll__contract_attribution_date %}
Reference date of the contract, to be compared against the success plan attribution window. Corresponds to the contract's First Contract Cycle Date, falling back to First Revenue Date / Activated Date / Created Date (in this specific order).
{% enddocs %}
