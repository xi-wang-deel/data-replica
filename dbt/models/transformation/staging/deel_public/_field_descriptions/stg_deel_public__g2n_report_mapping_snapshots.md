# stg_deel_public__g2n_report_mapping_snapshots

{% docs stg_deel_public__g2n_report_mapping_snapshots__g2n_report_mapping_id %}
Primary key for each row
{% enddocs %}

{% docs stg_deel_public__g2n_report_mapping_snapshots__payroll_report_column_id %}
Foreign key to employment.payroll_report_column table
{% enddocs %}

{% docs stg_deel_public__g2n_report_mapping_snapshots__g2n_report_id %}
Foreign key to public.g2n_report table
{% enddocs %}

{% docs stg_deel_public__g2n_report_mapping_snapshots__invoice_line_item_type %}
TBD
{% enddocs %}

{% docs stg_deel_public__g2n_report_mapping_snapshots__label %}
The label maps to the key in g2n_report_item data object
{% enddocs %}

{% docs stg_deel_public__g2n_report_mapping_snapshots__unit_of_measure %}
Categorical field that is usually either CURRENCY, DAYS, TEXT
{% enddocs %}

{% docs stg_deel_public__g2n_report_mapping_snapshots__sub_category_name %}
The sub category for each G2N report item key in the data object
{% enddocs %}

{% docs stg_deel_public__g2n_report_mapping_snapshots__category_name %}
The category for each G2N report item key in the data object
{% enddocs %}

{% docs stg_deel_public__g2n_report_mapping_snapshots__item_order %}
TBD
{% enddocs %}

{% docs stg_deel_public__g2n_report_mapping_snapshots__sub_category_order %}
TBD
{% enddocs %}

{% docs stg_deel_public__g2n_report_mapping_snapshots__category_order %}
TBD
{% enddocs %}

{% docs stg_deel_public__g2n_report_mapping_snapshots__appears_on_g2n %}
Boolean for if this label appears on G2N
{% enddocs %}

{% docs stg_deel_public__g2n_report_mapping_snapshots__included_in_g2n_report %}
Boolean for if this label appears on G2N report
{% enddocs %}

{% docs stg_deel_public__g2n_report_mapping_snapshots___fivetran_synced %}
Timestamp for when record was synced by Fivetran
{% enddocs %}

{% docs stg_deel_public__g2n_report_mapping_snapshots__updated_at %}
Timestamp for when record was updated last
{% enddocs %}

{% docs stg_deel_public__g2n_report_mapping_snapshots__created_at %}
Timestamp for when record was created
{% enddocs %}
