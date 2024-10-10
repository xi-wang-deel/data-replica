# int_api_logs_unioned

{% docs int_api_logs_unioned__worker_id %}
ID of the worker (employee) associated with the API request.
{% enddocs %}

{% docs int_api_logs_unioned__hris_profile_id %}
ID of the HRIS profile, referencing to `id` or `oid` in the `deel_public.hris_profiles` table.
{% enddocs %}

{% docs int_api_logs_unioned__is_contract_created %}
Flag whether a contract is created via Deel API.
{% enddocs %}

{% docs int_api_logs_unioned__is_contract_terminated %}
Flag whether a contract is terminated via Deel API.
{% enddocs %}

{% docs int_api_logs_unioned__is_employee_cost_calculator %}
Flag whether the employee cost calculator is used via Deel API.  
This feature helps clients figure out the total cost of hiring someone, including their salary, benefits, and other employer expenses. For more info [here](https://developer.deel.com/docs/employee-cost-calculator).
{% enddocs %}

{% docs int_api_logs_unioned__is_adjustment %}
Flag whether Adjustments API is called. Adjustments can be additions or deductions like bonuses, expenses, or custom adjustments specific to an organization. For more info [here](https://developer.deel.com/docs/getting-started-adjustments-api).
{% enddocs %}

{% docs int_api_logs_unioned__api_service %}
API service, can be `external-api` or `backend-api`.
{% enddocs %}
