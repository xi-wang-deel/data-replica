# stg_deel_employment__payroll_report_columns

{% docs stg_deel_employment__payroll_report_columns__payroll_legal_entity_id %}
Reference legal entity id from public schema, has default values on searches by prisma as null
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__payroll_report_column_id %}
Table PK
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__payroll_report_sub_category_id %}
FK to payroll report sub category table
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__add_to_employer_cost %}
TRUE if it is added to employer cost
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__appears_on_g2n %}
Whether this column can appear on G2N or not.
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__can_be_recurring %}
Indicates can item be recurring
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__category %}
The name of category
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__category_order %}
The order of category
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__client_payroll_report_label %}
Will replace label on client report if provided
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__countries %}
List of countries with payroll report column enabled
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__description %}
Item description
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__employer_cost_type %}
Embedded Payroll Funding Breakdown Employer Cost Type
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__is_adjustable %}
Whether this column is adjustable or not.
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__is_client_enabled %}
Specify if adjustment can be requested by client for off-cycle payment
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__is_deel_enabled %}
Specify if adjustment can be enabled by deel-admin for off-cycle payment
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__is_global %}
Whether this column is system generated or not.
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__is_included_in_g2n_report %}
Indicates if column should be included in the Deel G2N report file
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__is_supported_in_payroll_report %}
True if it is supported in payroll report
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__item_order %}
Item order in report hierarchy
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__label %}
The label of category
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__sub_category %}
The sub category name
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__sub_category_order %}
The sub category order
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__system_name %}
Name in system
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__tooltip %}
TBD
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__type %}
Report type
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__unit_of_measure %}
The unit of measure of the payroll report column. Could be:
- CURRENCY
- TEXT
- PERCENTAGE
- DAYS
- HOURS
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__created_at %}
Timestamp when the record was created
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns__updated_at %}
last time the record was updated
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns___fivetran_deleted %}
TRUE if the record was hard-deleted
{% enddocs %}

{% docs stg_deel_employment__payroll_report_columns___fivetran_synced %}
Timestamp when the record was synced to snowflake
{% enddocs %}


