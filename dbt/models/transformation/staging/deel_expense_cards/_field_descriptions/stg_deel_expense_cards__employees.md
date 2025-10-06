# stg_deel_expense_cards__employees

{% docs stg_deel_expense_cards__employees__legal_entity_id %}
Foreign key referencing the legal entity table
{% enddocs %}

{% docs stg_deel_expense_cards__employees__profile_id %}
The original employee profile id in BE, expense card is enabled/disabled for
{% enddocs %}

{% docs stg_deel_expense_cards__employees__employee_id %}
The primary key for the employee table
{% enddocs %}

{% docs stg_deel_expense_cards__employees__contract_oid %}
The contract oid of the employee’s contract
{% enddocs %}

{% docs stg_deel_expense_cards__employees__granted_access_by_profile_id %}
Reference to the profile that granted expense cards access for the employee
{% enddocs %}

{% docs stg_deel_expense_cards__employees__status %}
The status of the employee
{% enddocs %}

{% docs stg_deel_expense_cards__employees__max_monthly_budget %}
The maximum monthly budget for the employee
{% enddocs %}

{% docs stg_deel_expense_cards__employees___fivetran_synced %}
TBD
{% enddocs %}

{% docs stg_deel_expense_cards__employees__approved_at %}
The timestamp when the employee was approved
{% enddocs %}

{% docs stg_deel_expense_cards__employees__updated_at %}
record updated_at date
{% enddocs %}

{% docs stg_deel_expense_cards__employees__created_at %}
record created_at date
{% enddocs %}

{% docs stg_deel_expense_cards__employees__granted_access_at %}
The timestamp when the access was granted
{% enddocs %}
