 # stg_deel_earned_wage_access__withdrawal_requests

{% docs stg_deel_earned_wage_access__withdrawal_requests__ewa_withdrawal_requests_id %}
PK of withdrawal requests table
{% enddocs %}

{% docs stg_deel_earned_wage_access__withdrawal_requests__organization_id %}
Foreign key referencing the organizations table
{% enddocs %}

{% docs stg_deel_earned_wage_access__withdrawal_requests__reviewer_profile_id %}
Profile ID of the reviewer
{% enddocs %}

{% docs stg_deel_earned_wage_access__withdrawal_requests__withdrawal_id %}
Foreign key referencing the withdrawals table
{% enddocs %}

{% docs stg_deel_earned_wage_access__withdrawal_requests__status %}
The status of the withdrawal requests

PENDING_APPROVAL
APPROVED
REJECTED
{% enddocs %}

{% docs stg_deel_earned_wage_access__withdrawal_requests__reviewed_at %}
timestamp in which withdrawal request was reviewed
{% enddocs %}
