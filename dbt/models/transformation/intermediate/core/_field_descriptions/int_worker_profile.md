
# int_worker_profile

{% docs int_worker__worker_profile_type %}
Type of the worker according to the contract type they have.
contractor: profile_type = contractor and is_employee = false
employee (eor):profile_type = contractor and is_employee = true
hris_direct_employee: profile_type = hris_direct_employee
direct_employee (gp): profile_type = direct_employee
peo_employee: profile_type = peo_employee
Note: If there are multiple contracts associated with a single profile, this value shows the truth of the original profile table.
eg. contract 1: ic and contract 2: eor ->> worker_profile_type = 'employee' as there is only 1 profile for both contracts.
{% enddocs %}
