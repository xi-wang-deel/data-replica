# int_sales_crediting_bookings_union

{% docs int_sales_crediting_bookings_union__uid %}
Unique key looking at 'organization_id', 'opportunity_id', 'product_name_sfdc', 'crediting_owner_subtype', 'product_credit_type'
{% enddocs %}

{% docs int_sales_crediting_bookings_union__is_credited %}
Boolean to determine if the order form is creditable or not. If the crediting owner is the core AE then he product needs to be credit eligible and either synced and payment initiated and has a valid contract or superseded OR it needs to be is_monthly_in_arrears = true and signed. 
If it's a specialist crediting owner then the product needs to be credit eligible and signed or synced
{% enddocs %}

{% docs int_sales_crediting_bookings_union__is_monthly_in_arrears %}
Boolean to determine the accounting rule for this order form
{% enddocs %}

{% docs int_sales_crediting_bookings_union__is_product_credit_eligible %}
Boolean to determine if the product is credit eligible or not. This is defined as a mapping in the product_code_business_unit seed
{% enddocs %}

{% docs int_sales_crediting_bookings_union__is_signed %}
Boolean to determine if the signed date is null or not 
{% enddocs %}

{% docs int_sales_crediting_bookings_union__is_closed_won %}
Boolean to determine if the closed won date is null or not 
{% enddocs %}

{% docs int_sales_crediting_bookings_union__is_synced %}
Boolean to determine if the order form is synced to admin or not
{% enddocs %}

{% docs int_sales_crediting_bookings_union__is_payment_initiated %}
Boolean to determine if the first payment date is null or not 
{% enddocs %}


{% docs int_sales_crediting_bookings_union__is_superseded %}
Boolean to determine if the order form has been superseded by another
{% enddocs %}

{% docs int_sales_crediting_bookings_union__is_contract_in_other_org %}
Boolean to determine if the contract is assocaited with another org
{% enddocs %}

{% docs int_sales_crediting_bookings_union__product_category_comp %}
The specific product category used for compensation as defined in the product_code_business_unit seed
{% enddocs %}

{% docs int_sales_crediting_bookings_union__product_code %}
Salesforce product code 
{% enddocs %}

{% docs int_sales_crediting_bookings_union__superseding_product_type %}
Determines if the superseding order form product was added, removed, flat, expanded or retracted
{% enddocs %}

{% docs int_sales_crediting_bookings_union__is_product_sor %}
As defined in the product_code_business_unit seed for the particular product
{% enddocs %}

{% docs int_sales_crediting_bookings_union__crediting_owner_type %}
CORE or SPECIALIST. The crediting rules are different for these. Core AEs are usually the opportunity owner and the specialist assists on the deal
{% enddocs %}

{% docs int_sales_crediting_bookings_union__crediting_owner_subtype %}
Defines if the specialist is solutions consultant or account owner 
{% enddocs %}

{% docs int_sales_crediting_bookings_union__crediting_owner_id %}
Owner of the credit, either the core AE or the specialist
{% enddocs %}

{% docs int_sales_crediting_bookings_union__year_1 %}
Total order form amount for the product line in year 1
{% enddocs %}

{% docs int_sales_crediting_bookings_union__year_2 %}
Total order form amount for the product line in year 2
{% enddocs %}

{% docs int_sales_crediting_bookings_union__year_3 %}
Total order form amount for the product line in year 3
{% enddocs %}

{% docs int_sales_crediting_bookings_union__year_4 %}
Total order form amount for the product line in year 4
{% enddocs %}

{% docs int_sales_crediting_bookings_union__year_5 %}
Total order form amount for the product line in year 5
{% enddocs %}

{% docs int_sales_crediting_bookings_union__total_comittment_usd %}
Total overall commitment across all years inc
{% enddocs %}

{% docs int_sales_crediting_bookings_union__prior_commitment_usd %}
Total commitment for any renewed or superseded order forms 
{% enddocs %}

{% docs int_sales_crediting_bookings_union__crediting_date %}
If the owner type is core and is_credited and is_monthly_in_arrears then signed_date
If the owner type is core and is_credited then first_payment_date
If the owner type is specialist then the first date of signed_date, first_contract_created_date
If the credit isn't credited and not is_payment_initiated then current_date
{% enddocs %}

{% docs int_sales_crediting_bookings_union__crediting_month %}
Month for crediting date 
{% enddocs %}

{% docs int_sales_crediting_bookings_union__company_name %}
Company name associated with the account, using 'account_name' from Salesforce when available, otherwise falling back to the name from the Base Organization table.
{% enddocs %}

{% docs int_sales_crediting_bookings_union__incremental_commitment_usd %}
Incremental committed amount in USD, included only if the deal is superseding or a sales-led renewal. Otherwise, returns zero.
{% enddocs %}

{% docs int_sales_crediting_bookings_union__product_first_start_month %}
Month of the earliest product start date (product_first_start_date) for each opportunity ID and product.
{% enddocs %}