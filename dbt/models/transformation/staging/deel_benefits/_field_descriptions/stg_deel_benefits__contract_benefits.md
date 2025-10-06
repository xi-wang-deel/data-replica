# stg_deel_benefits__contract_benefits

{% docs  stg_deel_benefits__contract_benefits__ba_contract_benefit_id %}
Unique ID of the Contract Benefit. 

For Contract Benefits created before January 20 2025, this is the true unique ID. 
A single Contract Benefit changes over time.

For Contract Benefits created after Jaunary 20 2025, this ID represents a "snapshot" of a contract's enrollment to a benefit.
A single benefit enrollment is represented by multiple Contract Benefit ID's as it changes.

Therefore, the "true" unique key for benefit enrollments is the enrollment_to_employee_selection_id.
This field is present in int_ba_benefit_history_changelog, int_ba_benefits, and all other downstream models.
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__selected_benefit_provider_id %}
The benefit provider selected by the client.
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__selected_benefit_provider_plan_id %}
The BenefitProviderPlan selected by the Employee.
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__offered_through_qle_id %}
The qualifying life event through which the benefit was offered.
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__offered_through_oe_id %}
The open enrollment through which the benefit was offered.
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__rejection_reason %}
The reason why the benefit was rejected. Only applies to GP contracts
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__status %}
Contract Benefit Status. Can take the following values: 

AWAITING_ENROLLMENT - Enrollment is pending
AWAITING_CONTRACT_ACTIVATION - Contract start/activation is pending
OPTED_OUT - Employee opted-out of the benefit
EXPIRED - Benefit offer has expired
ENROLLED - Benefit is enrolled
NOT_ENROLLED - Benefit is no longer enrolled. Note that this status doesn't exist in the RAW data. Rather, we give status this value
when the raw status is ENROLLED but the benefit has been deleted or ended.
TERMINATED - New status (confirm with Benefits tech team)

{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__client_contribution_type %}
Stores the client contribution type at the moment of enrollment.
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__client_total_contribution %}
This is the total value the client committed to pay for the employee benefit. This total is the result of adding all client periodical contributions over the contract_benefit duration.
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__employee_total_contribution %}
This is the annual value the employee committed to pay for the benefit. 
This total is the result of adding all employee periodical contributions over a full year duration. 
Corresponds to Current Cycle Cost of Plan in Deel Admin.

Note that this column has a known issue where much of the time, it actually corresponds to the TOTAL added contribution by the employee plus the client.
These cases are best evaluated on a case-by-case basis.
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__ended_at %}
Timestamp when the employee opted-out of the benefit.
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__enrolled_at %}
The time from the moment the Employee enrolls into an offered benefit.
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__benefit_enrollment_window_starts_at %}
The time the benefit becomes available to enroll in.
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__benefit_enrollment_window_ends_at %}
The time the benefit is no longer available to enroll or make changes in.
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__first_billing_at %}
The time when the employee benefit billing will first commence.
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__cover_all %}
Flag indicating if benefit will fully cover the employee
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__cover_dependents %}
Flag indicating if benefit will cover dependents
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__contract_type %}
Type of contract e.g. gp/eor etc.
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__coverage_start_at %}
The time when the employee benefit coverage started.
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__billing_ended_at %}
The time when the employee benefit billing ended.
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__benefit_id %}
ID indicating the type of benefit (Healthcare, Life Insurance, etc.)
{% enddocs %}

{% docs  stg_deel_benefits__contract_benefits__event_id %}
ID indicating the event during which the benefit was offered
{% enddocs %}

{% docs stg_deel_benefits__contract_benefits__created_at %}
Timestamp when the Contract Benefit was created. 
Note that for benefits created after January 20 2025, this is when the current "snapshot" of the benefit's data was 
created - not the creation of the benefit itself.
{% enddocs %}