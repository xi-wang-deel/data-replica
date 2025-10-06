# rpt_onboarding_contract_attribution

{% docs rpt_onboarding_contract_attribution__attributed_opportunity_id %}
Success Plan ID attributed to the contract. In order for attribution to happen:
* Core: The contract must not have 'rejected' Status; The contract must have a First Revenue Date; The contract and the opportunity must belong to the same Organization ID; The contract and the opportunity must match on Primary Product Code; The Contract Attribution Date must fall on / after the 1st day of the month before the opportunity's Line Item Start Date; In case there's more than 1 opportunity associated with the contract, the latest one (based on Line Item Start Date) prevails
* Payroll: Attribution is done via success plan - by default, the opportunity associated with the success plan gets attributed to the contract.
{% enddocs %}

{% docs rpt_onboarding_contract_attribution__attributed_success_plan_id %}
Success Plan ID attributed to the contract. In order for attribution to happen:
* Core: The contract must not have 'rejected' Status; The contract must have a First Revenue Date; The contract and the success plan must belong to the same Organization ID; The contract and the success plan must match on Primary Product Code; The Contract Attribution Date must fall within the success plan's Attribution Window Beginning and Attribution Window End
* Payroll: The contract and the success plan must belong to the same Organization ID; The contract and the success plan must match on Primary Product Code; The contract and the success plan must match on Legal Entity ID or Country; The Contract Attribution Date must fall on / before the success plan's Attribution Window End
{% enddocs %}

{% docs rpt_onboarding_contract_attribution__attribution_strength %}
Strength of the opportunity attribution. This field is irrelevant for Payroll contract attribution - all records default to High Strength:
* High Strength: Contract Attribution Date is on the month of the Line Item Start Date or the month prior
* High Strength: Contract Attribution Date is within the 3 months after the month of the Line Item Start Date, and is still within the expected quantity associated with the opportunity's line item
* Low Strength: Contract is attributed to the same opportunity as another prior contract for the same worker and product
* Low Strength: Any other combination of contract / opportunity that does not fit within the conditions above
{% enddocs %}

{% docs rpt_onboarding_contract_attribution__is_strong_attribution %}
Flag indicating whether or not the attribution strength is high. This field is irrelevant for Payroll contract attribution - all records default to TRUE.
{% enddocs %}

{% docs rpt_onboarding_contract_attribution__contract_attribution_date %}
Reference date of the contract, to be compared against the opportunity / success plan attribution window:
* Core: Mininum date among Activated Date, Start Date, First Revenue Date and First Payment Date (any of these indicate that the contract is active)
* Payroll: First Contract Cycle Date, falling back to First Revenue Date / Activated Date / Created Date (in this specific order)
{% enddocs %}