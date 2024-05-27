# rpt_sales_crediting_arr

{% docs rpt_sales_crediting_arr__id %}
Ordered ID used for sorting and filtering in Deel Admin
{% enddocs %}

{% docs rpt_sales_crediting_arr__crediting_month %}
Month of the crediting event
{% enddocs %}

{% docs rpt_sales_crediting_arr__credit_at %}
The related crediting event timestamp
{% enddocs %}

{% docs rpt_sales_crediting_arr__credited_owner_id %}
SFDC User ID of the credited owner. Assigned Account owner at the date of the crediting event.
{% enddocs %}

{% docs rpt_sales_crediting_arr__contract_category %}
Category of the related contract or `organization` if not related to contract
{% enddocs %}

{% docs rpt_sales_crediting_arr__crediting_value_rule %}
Defines what rule specified by RevOps is being used for the credit calculation.
{% enddocs %}

{% docs rpt_sales_crediting_arr__crediting_window_start %}
Start of the new business crediting window. Defined by the date where the organization's first payment or deposit happened.
{% enddocs %}

{% docs rpt_sales_crediting_arr__crediting_window_end %}
End of the new business crediting window. Defined by RevOps Rules of Engagement based on owner team and segment.
{% enddocs %}

{% docs rpt_sales_crediting_arr__credited_mrr %}
The total credited MRR
{% enddocs %}

{% docs rpt_sales_crediting_arr__credited_arr %}
The total credited ARR (MRR * 12)
{% enddocs %}

{% docs rpt_sales_crediting_arr__segment %}
Segment of the assigned crediting owner in SFDC
{% enddocs %}

{% docs rpt_sales_crediting_arr__region %}
Region of the assigned crediting owner in SFDC
{% enddocs %}

{% docs rpt_sales_crediting_arr__sub_region %}
Sub-Region of the assigned crediting owner in SFDC
{% enddocs %}

{% docs rpt_sales_crediting_arr__credited_owner_team %}
Team of the assigned crediting owner in SFDC
{% enddocs %}

{% docs rpt_sales_crediting_arr__credited_owner_name %}
Name of the assigned crediting owner in SFDC
{% enddocs %}

{% docs rpt_sales_crediting_arr__credited_owner_email %}
Email of the assigned crediting owner in SFDC
{% enddocs %}

{% docs rpt_sales_crediting_arr__credited_owner_manager_sfdc %}
Manager name of the assigned crediting owner in SFDC
{% enddocs %}

{% docs rpt_sales_crediting_arr__credited_owner_manager_email_deelhr %}
Manager email of the assigned crediting owner in DeelHR
{% enddocs %}

{% docs rpt_sales_crediting_arr__credited_owner_job_title %}
Job title of the assigned crediting owner in DeelHR
{% enddocs %}

{% docs rpt_sales_crediting_arr__credit_status %}
Defines if it's new business or expansion
{% enddocs %}

{% docs rpt_sales_crediting_arr__account_id %}
SFDC Account ID for the credited organization
{% enddocs %}

{% docs rpt_sales_crediting_arr__company_name %}
Name of the credited organization
{% enddocs %}

{% docs rpt_sales_crediting_arr__organization_id %}
Organization ID of the credited organization
{% enddocs %}

{% docs rpt_sales_crediting_arr__contract_id %}
Contract ID of the credit line, when contract-related. Null if organization level.
{% enddocs %}

{% docs rpt_sales_crediting_arr__revenue_stream_id %}
Revenue stream ID assotiated with the crediting line
{% enddocs %}

{% docs rpt_sales_crediting_arr__is_window_exception %}
True if the crediting event falls inside a crediting window extension exception
{% enddocs %}

{% docs rpt_sales_crediting_arr__requested_exception_days %}
Number of days requested for the crediting window extension exception
{% enddocs %}

# rpt_sales_crediting_bookings

{% docs rpt_sales_crediting_bookings__id %}
Ordered ID used for sorting and filtering in Deel Admin
{% enddocs %}

{% docs rpt_sales_crediting_bookings__crediting_month %}
Month of the crediting event
{% enddocs %}

{% docs rpt_sales_crediting_bookings__account_id %}
SFDC Account ID for the credited organization
{% enddocs %}

{% docs rpt_sales_crediting_bookings__organization_id %}
Organization ID of the credited organization
{% enddocs %}

{% docs rpt_sales_crediting_bookings__company_name %}
Name of the credited organization
{% enddocs %}

{% docs rpt_sales_crediting_bookings__prepaid_contract %}
Prepaid Client Contract ID in Deel Admin
{% enddocs %}

{% docs rpt_sales_crediting_bookings__opportunity_id %}
Opportunity ID associated with the Order Form
{% enddocs %}

{% docs rpt_sales_crediting_bookings__contract_status %}
Status of the prepaid contract in Admin
{% enddocs %}

{% docs rpt_sales_crediting_bookings__billing_frequency %}
Billing Frequency of the prepaid contract in Admin
{% enddocs %}

{% docs rpt_sales_crediting_bookings__product %}
Product category from Order Form
{% enddocs %}

{% docs rpt_sales_crediting_bookings__contract_start_date %}
Start date of the prepaid contract in Admin
{% enddocs %}

{% docs rpt_sales_crediting_bookings__contract_end_date %}
End date of the prepaid contract in Admin
{% enddocs %}

{% docs rpt_sales_crediting_bookings__signed_date %}
Order form signed date
{% enddocs %}

{% docs rpt_sales_crediting_bookings__contract_created_at %}
Creation timestamp of the prepaid contract in Admin
{% enddocs %}

{% docs rpt_sales_crediting_bookings__first_payment_at %}
Time of first invoice payment
{% enddocs %}

{% docs rpt_sales_crediting_bookings__amount_source %}
Source of the amount information
{% enddocs %}

{% docs rpt_sales_crediting_bookings__year_1 %}
Amount planned for Year 1 in Order Form
{% enddocs %}

{% docs rpt_sales_crediting_bookings__year_2 %}
Amount planned for Year 2 in Order Form
{% enddocs %}

{% docs rpt_sales_crediting_bookings__year_3 %}
Amount planned for Year 3 in Order Form
{% enddocs %}

{% docs rpt_sales_crediting_bookings__year_4 %}
Amount planned for Year 4 in Order Form
{% enddocs %}

{% docs rpt_sales_crediting_bookings__year_5 %}
Amount planned for Year 5 in Order Form
{% enddocs %}

{% docs rpt_sales_crediting_bookings__credited_owner_type %}
Type of the credited owner either `CORE` or `SPECIALIST`
{% enddocs %}

{% docs rpt_sales_crediting_bookings__credited_owner_id %}
SFDC User ID of the credited owner. Assigned Account owner at the date of the crediting event.
{% enddocs %}

{% docs rpt_sales_crediting_bookings__credited_owner_name %}
Name of the assigned crediting owner in SFDC
{% enddocs %}

{% docs rpt_sales_crediting_bookings__credited_owner_email %}
Email of the assigned crediting owner in SFDC
{% enddocs %}

{% docs rpt_sales_crediting_bookings__credited_owner_manager_sfdc %}
Manager name of the assigned crediting owner in SFDC
{% enddocs %}

{% docs rpt_sales_crediting_bookings__credited_owner_manager_email_deelhr %}
Manager email of the assigned crediting owner in DeelHR
{% enddocs %}

{% docs rpt_sales_crediting_bookings__credited_owner_job_title %}
Job title of the assigned crediting owner in DeelHR
{% enddocs %}

{% docs rpt_sales_crediting_bookings__region %}
Region of the assigned crediting owner in SFDC
{% enddocs %}

{% docs rpt_sales_crediting_bookings__sub_region %}
Sub-Region of the assigned crediting owner in SFDC
{% enddocs %}

{% docs rpt_sales_crediting_bookings__crediting_window_start %}
Start of the new business crediting window. Defined by the date where the organization's first payment or deposit 
{% enddocs %}

{% docs rpt_sales_crediting_bookings__crediting_window_end %}
End of the new business crediting window. Defined by RevOps Rules of Engagement based on owner team and segment.
{% enddocs %}

{% docs rpt_sales_crediting_bookings__credit_at %}
The related crediting event date. For `CORE` owners it is the `first_payment_at` and for `SPECIALIST` owners it is the `contract_created_at` date.
{% enddocs %}

{% docs rpt_sales_crediting_bookings__segment %}
Segment of the assigned crediting owner in SFDC
{% enddocs %}

{% docs rpt_sales_crediting_bookings__credit_status %}
Defines if it's new business or expansion
{% enddocs %}

{% docs rpt_sales_crediting_bookings__is_window_exception %}
True if the crediting event falls inside a crediting window extension exception
{% enddocs %}

{% docs rpt_sales_crediting_bookings__requested_exception_days %}
Number of days requested for the crediting window extension exception
{% enddocs %}