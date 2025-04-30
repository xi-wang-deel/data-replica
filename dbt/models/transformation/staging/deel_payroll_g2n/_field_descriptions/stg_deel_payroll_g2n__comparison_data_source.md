# stg_deel_payroll_g2n__comparison_data_source

{% docs stg_deel_payroll_g2n__comparison_data_source__comparison_data_source_id %}
Unique identifier for the comparison data source record. This ID ties the data source to specific comparison runs
{% enddocs %}

{% docs stg_deel_payroll_g2n__comparison_data_source__comparison_data_group_id %}
Foreign key referencing the group to which this data source belongs
{% enddocs %}

{% docs stg_deel_payroll_g2n__comparison_data_source__payroll_event_id %}
Identifier of the payroll cycle associated with this comparison. Extracted from the metadata field
{% enddocs %}

{% docs stg_deel_payroll_g2n__comparison_data_source__comparison_type %}
Specifies the type of comparison, such as 'ICP_G2N'
{% enddocs %}

{% docs stg_deel_payroll_g2n__comparison_data_source__created_at %}
Timestamp indicating when the comparison data source was created
{% enddocs %}

{% docs stg_deel_payroll_g2n__comparison_data_source__updated_at %}
Timestamp indicating the update to the comparison data source
{% enddocs %}

{% docs stg_deel_payroll_g2n__comparison_data_source__metadata %}
Semi-structured JSON field containing additional context, such as 'eventId'
{% enddocs %}
