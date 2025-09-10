# int_deel_it_laptop_config_costs

{% docs int_deel_it_laptop_config_costs__contract_id %}
Unique identifier for the contract that requires laptop configuration services. Links to the source contract record.
{% enddocs %}

{% docs int_deel_it_laptop_config_costs__config_count %}
Number of laptop configurations required for this contract based on invoice entries.
{% enddocs %}

{% docs int_deel_it_laptop_config_costs__implementation_hours %}
Calculated implementation hours based on configuration count. Formula: 0.4 * config_count.
{% enddocs %}

{% docs int_deel_it_laptop_config_costs__total_hours %}
Total hours required including setup and implementation. Formula: 2 + 6 + implementation_hours.
{% enddocs %}

{% docs int_deel_it_laptop_config_costs__total_cost %}
Total cost in USD for all configuration work. Formula: total_hours * 27.0 (hourly rate).
{% enddocs %}

{% docs int_deel_it_laptop_config_costs__cost_per_config %}
Cost per individual configuration. Formula: total_cost / config_count.
{% enddocs %}

{% docs int_deel_it_laptop_config_costs__laptop_config_cost_usd %}
Final laptop configuration cost in USD. Applies minimum of 54 USD or calculated cost_per_config.
{% enddocs %}
