# rpt_order_form_line_items

{% docs rpt_order_form_line_items__account_owner_id %}
Salesforce Account Owner ID.
{% enddocs %}

{% docs rpt_order_form_line_items__client_billing_entity_id %}
Legal Entity Billing ID stated OF in Admin.
{% enddocs %}

{% docs rpt_order_form_line_items__line_item_id %}
Salesforce Line Item ID, or a concatenated key for admin-only order forms.
{% enddocs %}

{% docs rpt_order_form_line_items__opportunity_id %}
Salesforce Opportunity ID. Synced OFs will have this ID as their sync reference.
{% enddocs %}

{% docs rpt_order_form_line_items__organization_id %}
Organization ID from dim_organization.
Prioritizes the Organization ID from the synced OF.
For Salesforce-only OFs, uses the Organization ID associated with the Salesforce Account.
{% enddocs %}

{% docs rpt_order_form_line_items__prepaid_contract_id %}
The prepaid_billing_client_contract_id of the OF in Admin.
{% enddocs %}

{% docs rpt_order_form_line_items__account_owner_name %}
Salesforce Account Owner ID's Name.
{% enddocs %}

{% docs rpt_order_form_line_items__account_owner_region %}
Salesforce Account Owner's Region.
{% enddocs %}

{% docs rpt_order_form_line_items__account_owner_segment %}
Salesforce Account Owner's Segment.
{% enddocs %}

{% docs rpt_order_form_line_items__account_owner_sub_region %}
Salesforce Account Owner's Sub Region.
{% enddocs %}

{% docs rpt_order_form_line_items__calculated_product_duration_months %}
Recalculated number of months between product start and end date. Sometimes different from duration stated in Line Item.
{% enddocs %}

{% docs rpt_order_form_line_items__committed_annual_recurring_revenue %}
Committed ARR. Equal to MRR * 12.
{% enddocs %}

{% docs rpt_order_form_line_items__committed_monthly_recurring_revenue %}
Committed recurring revenue for each month.
{% enddocs %}

{% docs rpt_order_form_line_items__committed_one_time_revenue %}
Committed one-time revenue.
{% enddocs %}

{% docs rpt_order_form_line_items__committed_primary_recurring_quantity %}
Committed quantity, only for the main products that drive seat pricing. See 'Quantity Type' field. Not available for admin-only order forms.
{% enddocs %}

{% docs rpt_order_form_line_items__committed_quantity %}
Listed quantity in the opportunity line item. For recurring line items, this is the monthly quantity. Not available for admin-only order forms.
{% enddocs %}

{% docs rpt_order_form_line_items__committed_recurring_revenue %}
Total committed recurring revenue between the Committed Revenue Start Month and End Month.
{% enddocs %}

{% docs rpt_order_form_line_items__committed_revenue %}
Total committed revenue (recurring and one-time) from the full duration of this line item.
{% enddocs %}

{% docs rpt_order_form_line_items__committed_revenue_end_month %}
Last month of the Committed Revenue. Equal to Start Month for one-time fees.
{% enddocs %}

{% docs rpt_order_form_line_items__committed_revenue_start_month %}
First month of the Committed Revenue.
{% enddocs %}

{% docs rpt_order_form_line_items__country_name %}
Country listed in Opportunity Line Item. Empty if no country is specified.
{% enddocs %}

{% docs rpt_order_form_line_items__is_committed_revenue_now %}
Whether the current date is between the Committed Revenue Start Month and End Month.
{% enddocs %}

{% docs rpt_order_form_line_items__is_recurring %}
Whether the product code is considered a recurring. For admin-only OFs, any primary product that has a duration longer than 1 month is considered recurring.
{% enddocs %}

{% docs rpt_order_form_line_items__order_form_duration_years %}
Duration of the OF in years. Minimum 1 year.
{% enddocs %}

{% docs rpt_order_form_line_items__organization_name %}
Name of Organization. Uses dim_organization where possible, but if the underlying OF is not linked to an Organization, then it uses SF Account name.
{% enddocs %}

{% docs rpt_order_form_line_items__primary_product_code %}
Primary Product Code of the Salesforce Product Code.
For Admin-only OFs, makes the simplifying assumption that the categories in the order cost allocation are equivalent to primary products.
For Admin-only OFs without an order cost allocation, assigns the code 'missing_product'.
{% enddocs %}

{% docs rpt_order_form_line_items__product_duration_months %}
Months between product start date and end date. Minimum 1 month.
{% enddocs %}

{% docs rpt_order_form_line_items__quantity_type %}
'primary_recurring' for the main products that drive the seat-based pricing.
'secondary_recurring' for add-on products.
'one-time' for one-time products.
{% enddocs %}

{% docs rpt_order_form_line_items__source %}
Data is from Salesforce or Admin. Synced OFs uses Salesforce line item data.
{% enddocs %}

{% docs rpt_order_form_line_items__sync_status %}
Data can be from a Synced order form, or might only exist from either source.
{% enddocs %}

{% docs rpt_order_form_line_items__unique_key %}
Generated from Prepaid Contract ID and Line Item ID.
Requires both since a Line Item may be split among different Prepaid Contracts.
{% enddocs %}

{% docs rpt_order_form_line_items__year_1_committed_annual_recurring_revenue %}
Committed ARR in Year 1. Equal to MRR * 12.
{% enddocs %}

{% docs rpt_order_form_line_items__year_1_committed_monthly_recurring_revenue %}
Committed recurring revenue for each month in Year 1.
{% enddocs %}

{% docs rpt_order_form_line_items__year_1_committed_one_time_revenue %}
Committed one-time revenue in Year 1.
{% enddocs %}

{% docs rpt_order_form_line_items__year_1_committed_primary_recurring_quantity %}
Committed quantity in Year 1, only for the main products that drive seat pricing. See 'Quantity Type' field. Not available for admin-only order forms.
{% enddocs %}

{% docs rpt_order_form_line_items__year_1_committed_quantity %}
Total committed revenue (recurring and one-time) in Year 1.
{% enddocs %}

{% docs rpt_order_form_line_items__year_1_committed_recurring_revenue %}
Total committed recurring revenue in Year 1.
{% enddocs %}

{% docs rpt_order_form_line_items__year_1_committed_revenue %}
Total committed recurring revenue in Year 1.
{% enddocs %}

{% docs rpt_order_form_line_items__first_invoice_date %}
Total committed revenue (recurring and one-time) in Year 1.
{% enddocs %}

{% docs rpt_order_form_line_items__product_end_date %}
Last day the line item is active.
{% enddocs %}

{% docs rpt_order_form_line_items__product_start_date %}
First day the line item is active.
{% enddocs %}

{% docs rpt_order_form_line_items__signed_at %}
When the Salesforce Opportunity moved to DealHub Status = WON.
If missing, takes the minimum created date for all synced OFs.
If Admin-only, takes the date the OF created date.
{% enddocs %}