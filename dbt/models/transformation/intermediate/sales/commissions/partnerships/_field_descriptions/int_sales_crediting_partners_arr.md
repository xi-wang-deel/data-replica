# int_sales_crediting_partners_arr

{% docs int_sales_crediting_partners_arr__uid %}
UID created from the comp arr uid and the pro id 
{% enddocs %}

{% docs int_sales_crediting_partners_arr__revenue_type %}
Look at the first credit date for each revenue_stream_id, if the crediting date for this credit is after that date then stamped with 'existing product' else 'cross sell'
{% enddocs %}

{% docs int_sales_crediting_partners_arr__is_first_credit_for_product %}
True if this credit is on the same date as when the primary product was first credited on this account
{% enddocs %}

{% docs int_sales_crediting_partners_arr__is_partner_credit_due %}
Boolean to determine if the partner is due credit:
If is_reseller then true.
If the credit is a new business credit then true.
If is_sor_extension then true.
If the credit is an expansion credit and it's a new product being sold (is_first_credit_for_product) and the partner was involved in sourcing the deal then true.
Else false.
{% enddocs %}

{% docs int_sales_crediting_partners_arr__first_credit_from_date %}
The minimum credit_from_date for the account and partner_account_owner.
If the account is a reseller then the credit_from_date is the account creation date.
If it's not a reseller then it's the sales qualified date on the opportunity the PRO is connected to.
{% enddocs %}

{% docs int_sales_crediting_partners_arr__credit_window_length %}
Number of days between crediting_window_start_ and crediting_window_end_.
{% enddocs %}

{% docs int_sales_crediting_partners_arr__expansion_crediting_window_end %}
An extended crediting_window_end by doubling the crediting window length.
Implemented by adding `crediting_window_length` to `crediting_window_end_`.
{% enddocs %}

{% docs int_sales_crediting_partners_arr__is_sor_extension %}
SOR products have a special window crediting extension: MM for 12 months and ENT unbounded for SOR products.
{% enddocs %}

{% docs int_sales_crediting_partners_arr__partner_crediting_arr %}
If `is_partner_credit_due` is true, then this multiplies the `credited_arr` by `partner_manager_attribution_value`.
{% enddocs %}