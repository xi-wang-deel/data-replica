# fact_payroll_items_source

{% docs fact_payroll_items_source__unique_key %}
Unique identifier for each row in the table. Combination of g2n_report_item_id and item_name
{% enddocs %}

{% docs fact_payroll_items_source__g2n_report_item_id %}
Unique identifier for the G2N report item
{% enddocs %}

{% docs fact_payroll_items_source__g2n_report_id %}
Unique identifier for the Deel G2N report
{% enddocs %}

{% docs fact_payroll_items_source__contract_id %}
Unique identifier for the related contract that payroll is being executed for
{% enddocs %}

{% docs fact_payroll_items_source__organization_id %}
Unique identifier for the Organization on Deel
{% enddocs %}

{% docs fact_payroll_items_source__client_legal_entity_id %}
Unique identifier for the Client's legal entity that payroll is being run for
{% enddocs %}

{% docs fact_payroll_items_source__payroll_event_id %}
Unique identifier for the payroll cycle on Deel
{% enddocs %}

{% docs fact_payroll_items_source__item_name %}
Text description of the G2N report item
{% enddocs %}

{% docs fact_payroll_items_source__item_value %}
String field with the value for the G2N report item. This can be either a text or currency value, as indicated by the unit of measure field
{% enddocs %}

{% docs fact_payroll_items_source__category_name %}
Category on Deel for the G2N report item
{% enddocs %}

{% docs fact_payroll_items_source__sub_category_name %}
Sub-category on Deel for the G2N report item
{% enddocs %}

{% docs fact_payroll_items_source__unit_of_measure %}
Unit of measure field from Deel that indicates whether the G2N report item is text or currency-based
{% enddocs %}