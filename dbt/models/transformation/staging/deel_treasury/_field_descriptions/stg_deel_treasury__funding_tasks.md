# stg_deel_treasury__funding_tasks
{% docs deel_treasury__funding_tasks__funding_tasks_id %}
pk
{% enddocs %}

{% docs deel_treasury__funding_tasks__financial_account_id %}
Reference to financial account
{% enddocs %}

{% docs deel_treasury__funding_tasks__deel_legal_entity_id %}
Deel legal entity id
{% enddocs %}

{% docs deel_treasury__funding_tasks__payout_package_id %}
Payout package id
{% enddocs %}

{% docs deel_treasury__funding_tasks__transfer_id %}
Reference to the transfer generated from the funding task.
{% enddocs %}

{% docs deel_treasury__funding_tasks__country_code %}
FK to country code for the funding task
{% enddocs %}

{% docs deel_treasury__funding_tasks__funding_status %}
The status of the funding (INSUFFICIENT, FUNDED, EXECUTING)
{% enddocs %}

{% docs deel_treasury__funding_tasks__funding_type %}
The type of the funding (INTERNAL, EXTERNAL)
{% enddocs %}

{% docs deel_treasury__funding_tasks__payout_type %}
The payout type of the funding (EOR_OFFCYCLE, GP_LIABILITIES, EOR_SALARY, GP_SALARY, EOR_LIABILITIES)
{% enddocs %}

{% docs deel_treasury__funding_tasks__product %}
The product of the account (EOR, GP)
{% enddocs %}

{% docs deel_treasury__funding_tasks__amount_total %}
Total amount that should be paid from this account for this funding task.
{% enddocs %}

{% docs deel_treasury__funding_tasks__amount_paid %}
Total amount that was paid for this funding task.
{% enddocs %}

{% docs deel_treasury__funding_tasks__external_funded_amount %}
Total amount that was funded externaly.
{% enddocs %}

{% docs deel_treasury__funding_tasks__external_funded %}
Total amount that was funded.
{% enddocs %}

{% docs deel_treasury__funding_tasks__funding_amount %}
Funding amount
{% enddocs %}

{% docs deel_treasury__funding_tasks__buffer_percent %}
Buffer percent used for forecast calculation. Min 0, Max 100.
{% enddocs %}

{% docs deel_treasury__funding_tasks__funded_amount %}
The amount funded for this account on this month through the platform.
{% enddocs %}

{% docs deel_treasury__funding_tasks__previous_month_salaries_total %}
Previous month salaries total paid from this account.
{% enddocs %}

{% docs deel_treasury__funding_tasks__previous_month_liabilities_total %}
Previous month liabilities total paid from this account.
{% enddocs %}

{% docs deel_treasury__funding_tasks__mark_as_funded %}
Flag to be used to mark account as funded although forecast amount > funded amount.
{% enddocs %}

{% docs deel_treasury__funding_tasks__cycle_at %}
Payroll cycle date
{% enddocs %}

{% docs deel_treasury__funding_tasks__due_at %}
The due date when task must be funded.
{% enddocs %}

{% docs deel_treasury__funding_tasks__payout_executing_at %}
Payout execution time
{% enddocs %}

{% docs deel_treasury__funding_tasks__external_funded_at %}
Funded at
{% enddocs %}

{% docs deel_treasury__funding_tasks__created_at %}
Created at
{% enddocs %}

{% docs deel_treasury__funding_tasks__updated_at %}
Updated at
{% enddocs %}