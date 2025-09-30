# int_onboarding_contract_attribution

{% docs int_onboarding_contract_attribution__attributed_success_plan_id %}
Success Plan ID attributed to the contract. In order for attribution to happen:
* Core: The contract must not have 'rejected' Status; The contract must have a First Revenue Date; The contract and the success plan must belong to the same Organization ID; The contract and the success plan must match on Primary Product Code; The Contract Attribution Date must fall within the success plan's Attribution Window Beginning and Attribution Window End
* Payroll: The contract and the success plan must belong to the same Organization ID; The contract and the success plan must match on Primary Product Code; The contract and the success plan must match on Legal Entity ID or Country; The Contract Attribution Date must fall on / before the success plan's Attribution Window End
{% enddocs %}

{% docs int_onboarding_contract_attribution__contract_attribution_date %}
Reference date of the contract, to be compared against the opportunity / success plan attribution window:
* Core: Mininum date among Activated Date, Start Date, First Revenue Date and First Payment Date (any of these indicate that the contract is active)
* Payroll: First Contract Cycle Date, falling back to First Revenue Date / Activated Date / Created Date (in this specific order)
{% enddocs %}