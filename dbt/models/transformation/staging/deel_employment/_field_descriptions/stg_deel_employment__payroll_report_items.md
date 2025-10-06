# stg_deel_employment__payroll_report_items

{% docs stg_deel_employment__payroll_report_items__employment_payroll_event_id %}
FK to employment.employment_payroll_events table
{% enddocs %}

{% docs stg_deel_employment__payroll_report_items__payroll_report_column_id %}
FK to employment.payroll_report_columns table
{% enddocs %}

{% docs stg_deel_employment__payroll_report_items__payroll_report_item_id %}
Table PK.
{% enddocs %}

{% docs stg_deel_employment__payroll_report_items__last_change_by %}
ID of user that did last change
{% enddocs %}

{% docs stg_deel_employment__payroll_report_items__source %}
The source of the payroll report item. It could be:
- PLATFORM: changes done using UI operation. Could be manual and bulk edit and cannot differentiate them for now (June 4th)
- PUBLIC_API: changes done using third party integrations, embedded payroll, etc
- EXTERNAL_INTEGRATION: changes done using integrations build by the integrations team
- RECURRING_AUTOMATION: changes done using recurring items created by the platform
{% enddocs %}

{% docs stg_deel_employment__payroll_report_items__value %}
May hold employee name and company name
{% enddocs %}

{% docs stg_deel_employment__payroll_report_items__ytd_value %}
Stores the year to date value for that given item
{% enddocs %}

{% docs stg_deel_employment__payroll_report_items__created_at %}
Timestamp when the payroll report item record was created
{% enddocs %}

{% docs stg_deel_employment__payroll_report_items__updated_at %}
Timestamp when the payroll report item record was last updated
{% enddocs %}

{% docs stg_deel_employment__payroll_report_items__qtd_value %}
Stores the quarter to date value for that given item
{% enddocs %}

{% docs stg_deel_employment__payroll_report_items__source_name %}
Source identifier for the payroll report item (e.g. originating system or module or external integration)
{% enddocs %}

{% docs stg_deel_employment__payroll_report_items__entry_method %}
Method used to enter the payroll report item data (BULK_EDIT or MANUAL)
{% enddocs %}

{% docs stg_deel_employment__payroll_report_items__is_overwritten %}
If the payroll report item is overwritten
{% enddocs %}
