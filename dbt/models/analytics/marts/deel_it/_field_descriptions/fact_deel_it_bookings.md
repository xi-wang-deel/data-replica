#fact_deel_it_bookings

{% docs fact_deel_it_bookings__reporting_date %}
The date when the booking was reported or recorded in the system. This is the primary date dimension for the fact table.
{% enddocs %}

{% docs fact_deel_it_bookings__reporting_month %}
The month when the booking was reported, derived from reporting_date. Used for monthly aggregations and analysis.
{% enddocs %}

{% docs fact_deel_it_bookings__reporting_quarter %}
The quarter when the booking was reported, derived from reporting_date. Used for quarterly reporting and analysis.
{% enddocs %}

{% docs fact_deel_it_bookings__reporting_quarter_reverse_age %}
The reverse age of the reporting quarter, calculated as the number of quarters from the current quarter. Used for cohort analysis and time-based comparisons.
{% enddocs %}

{% docs fact_deel_it_bookings__reporting_type %}
The type of booking being reported (e.g., 'invoice', 'booking', 'adjustment'). Indicates the source or nature of the TCV entry.
{% enddocs %}

{% docs fact_deel_it_bookings__end_user_country_code %}
ISO country code of the end user location where the service is being delivered.
{% enddocs %}

{% docs fact_deel_it_bookings__end_user_country_name %}
Full country name of the end user location where the service is being delivered.
{% enddocs %}

{% docs fact_deel_it_bookings__end_user_region %}
Geographic region of the end user location (e.g., 'EMEA', 'APAC', 'Americas').
{% enddocs %}

{% docs fact_deel_it_bookings__billing_entity_region %}
Geographic region of the billing entity responsible for invoicing the customer.
{% enddocs %}

{% docs fact_deel_it_bookings__billing_entity_country_name %}
Country name of the billing entity responsible for invoicing the customer.
{% enddocs %}

{% docs fact_deel_it_bookings__billing_entity_default_country_name %}
Default country name of the billing entity, used when specific billing entity country is not available.
{% enddocs %}

{% docs fact_deel_it_bookings__billing_entity_default_country_region %}
Default region of the billing entity, used when specific billing entity region is not available.
{% enddocs %}

{% docs fact_deel_it_bookings__tcv_source_type %}
Indicates the source type of the Total Contract Value (TCV) - whether it comes from bookings, invoices, or other sources.
{% enddocs %}

{% docs fact_deel_it_bookings__organization_id %}
Unique identifier for the organization/customer. This is the primary foreign key linking to the organizations dimension.
{% enddocs %}

{% docs fact_deel_it_bookings__organization_name %}
Name of the organization/customer for this booking.
{% enddocs %}

{% docs fact_deel_it_bookings__cohort_start_date %}
The start date of the customer cohort that this organization belongs to. Used for cohort analysis and customer lifecycle tracking.
{% enddocs %}

{% docs fact_deel_it_bookings__cohort_name %}
Name or identifier of the customer cohort that this organization belongs to.
{% enddocs %}

{% docs fact_deel_it_bookings__is_deel %}
Boolean flag indicating whether this booking is for a Deel customer (true) or external customer (false).
{% enddocs %}

{% docs fact_deel_it_bookings__payment_schema %}
The payment schema or method used for this booking (e.g., 'monthly', 'annual', 'one-time').
{% enddocs %}

{% docs fact_deel_it_bookings__tcv %}
Total Contract Value in the original currency of the booking.
{% enddocs %}

{% docs fact_deel_it_bookings__currency %}
The original currency of the TCV amount (e.g., 'USD', 'EUR', 'GBP').
{% enddocs %}

{% docs fact_deel_it_bookings__tcv_gbp %}
Total Contract Value converted to British Pounds (GBP) using the applicable exchange rate.
{% enddocs %}

{% docs fact_deel_it_bookings__tcv_usd %}
Total Contract Value converted to US Dollars (USD) using the applicable exchange rate.
{% enddocs %}

{% docs fact_deel_it_bookings__tcv_eur %}
Total Contract Value converted to Euros (EUR) using the applicable exchange rate.
{% enddocs %}

{% docs fact_deel_it_bookings__tcv_discount_gbp %}
Discount amount applied to the TCV in GBP currency.
{% enddocs %}

{% docs fact_deel_it_bookings__tcv_discount_usd %}
Discount amount applied to the TCV in USD currency.
{% enddocs %}

{% docs fact_deel_it_bookings__tcv_discount_eur %}
Discount amount applied to the TCV in EUR currency.
{% enddocs %}

{% docs fact_deel_it_bookings__fx_rate_date %}
The date when the foreign exchange rate was applied for currency conversion.
{% enddocs %}

{% docs fact_deel_it_bookings__fx_rate_to_gbp %}
Foreign exchange rate used to convert the original currency to GBP.
{% enddocs %}

{% docs fact_deel_it_bookings__fx_rate_to_usd %}
Foreign exchange rate used to convert the original currency to USD.
{% enddocs %}

{% docs fact_deel_it_bookings__fx_rate_to_eur %}
Foreign exchange rate used to convert the original currency to EUR.
{% enddocs %}

{% docs fact_deel_it_bookings__recurring_vs_one_off %}
Indicates whether this booking is for recurring revenue (e.g., monthly subscriptions) or one-off payments.
{% enddocs %}

{% docs fact_deel_it_bookings__product_type %}
Type of product or service being booked (e.g., 'equipment', 'software', 'services').
{% enddocs %}

{% docs fact_deel_it_bookings__invoice_entry_id %}
Unique identifier for the invoice entry associated with this booking.
{% enddocs %}

{% docs fact_deel_it_bookings__contract_id %}
Unique identifier for the contract associated with this booking.
{% enddocs %}

{% docs fact_deel_it_bookings__rental_contract_id %}
Unique identifier for the rental contract associated with this booking, if applicable.
{% enddocs %}

{% docs fact_deel_it_bookings__purchase_contract_id %}
Unique identifier for the purchase contract associated with this booking, if applicable.
{% enddocs %}

{% docs fact_deel_it_bookings__contract_addon_id %}
Unique identifier for any contract add-ons associated with this booking.
{% enddocs %}

{% docs fact_deel_it_bookings__bundle_type %}
Type of bundle or package that this booking belongs to, if applicable.
{% enddocs %}

{% docs fact_deel_it_bookings__attainment_multiplier %}
Multiplier applied to the TCV for attainment calculations, used in sales performance tracking.
{% enddocs %}

{% docs fact_deel_it_bookings__attainment_billing_uplift %}
Billing uplift factor applied for attainment calculations.
{% enddocs %}

{% docs fact_deel_it_bookings__attainment_gbp %}
Attainment amount in GBP currency, calculated using the attainment multiplier and billing uplift.
{% enddocs %}

{% docs fact_deel_it_bookings__attainment_usd %}
Attainment amount in USD currency, calculated using the attainment multiplier and billing uplift.
{% enddocs %}

{% docs fact_deel_it_bookings__salesforce_account_id %}
Unique identifier for the Salesforce account associated with this organization.
{% enddocs %}

{% docs fact_deel_it_bookings__org_decile_all_time %}
Organization's decile ranking based on all-time Total Contract Value (TCV) performance. Ranges from 1-11, where 1 represents the lowest TCV and 11 represents the highest TCV.
{% enddocs %}

{% docs fact_deel_it_bookings__org_decile_monthly %}
Organization's decile ranking based on monthly Total Contract Value (TCV) performance for the specific reporting month. Ranges from 1-11, where 1 represents the lowest monthly TCV and 11 represents the highest monthly TCV.
{% enddocs %}

{% docs fact_deel_it_bookings__first_order_date %}
Date when the organization placed their first order. Used for customer lifecycle analysis and new vs. expansion revenue classification.
{% enddocs %}

{% docs fact_deel_it_bookings__handover_date %}
Date when the customer was handed over from sales to customer success team. Used for customer lifecycle tracking.
{% enddocs %}

{% docs fact_deel_it_bookings__contract_signed_date %}
Date when the contract was signed by the customer. Used for contract lifecycle tracking.
{% enddocs %}

{% docs fact_deel_it_bookings__customer_acquisition_channel_l1 %}
Level 1 customer acquisition channel that brought in this customer (e.g., 'Direct', 'Partner', 'Referral', 'Not in Salesforce').
{% enddocs %}

{% docs fact_deel_it_bookings__supplier_name %}
Name of the supplier who provided the main item for this contract. Derived from the contract-to-supplier mapping.
{% enddocs %}

{% docs fact_deel_it_bookings__shipment_type %}
Type of shipment associated with this booking (e.g., 'standard', 'express', 'overnight').
{% enddocs %}

{% docs fact_deel_it_bookings__shipment_warehouse_name %}
Name of the warehouse from which the shipment originated.
{% enddocs %}

{% docs fact_deel_it_bookings__shipment_warehouse_country_name %}
Country name of the warehouse from which the shipment originated.
{% enddocs %}

{% docs fact_deel_it_bookings__shipment_warehouse_country_region %}
Geographic region of the warehouse from which the shipment originated.
{% enddocs %}

{% docs fact_deel_it_bookings__is_shipment_warehouse_in_core_country %}
Boolean flag indicating whether the shipment warehouse is located in a core country for the business.
{% enddocs %}

{% docs fact_deel_it_bookings__is_shipment_from_hofy_warehouse %}
Boolean flag indicating whether the shipment originated from a Hofy-owned warehouse.
{% enddocs %}

{% docs fact_deel_it_bookings__is_shipment_from_main_hofy_warehouse %}
Boolean flag indicating whether the shipment originated from the main Hofy warehouse.
{% enddocs %}

{% docs fact_deel_it_bookings__shipment_warehouse_type %}
Type of warehouse from which the shipment originated (e.g., 'Hofy Owned', 'Partner', 'No Shipment').
{% enddocs %}

{% docs fact_deel_it_bookings__is_within_org_first_3_months %}
Boolean flag indicating whether this booking occurred within the first 3 months of the organization's first order. Used for new customer analysis.
{% enddocs %}

{% docs fact_deel_it_bookings__new_or_expansion_tcv %}
Classification of the TCV as either 'New TCV' (from new customers or within first 3 months) or 'Expansion TCV' (from existing customers beyond first 3 months).
{% enddocs %}

{% docs fact_deel_it_bookings__hofy_account_owner %}
Name of the Hofy account owner responsible for this customer account. This field combines data from both Salesforce and Deel IT systems.
{% enddocs %}

{% docs fact_deel_it_bookings__hofy_opportunity_owner %}
Name of the Hofy opportunity owner who managed the sales opportunity that led to this booking.
{% enddocs %}

{% docs fact_deel_it_bookings__hofy_sales_territory %}
Sales territory assigned to this customer account in the Hofy system.
{% enddocs %}

{% docs fact_deel_it_bookings__company_size_segment %}
Company size segment classification for this customer (e.g., 'SMB', 'Mid-Market', 'Enterprise').
{% enddocs %}

{% docs fact_deel_it_bookings__industry_l1 %}
Level 1 industry classification for this customer organization.
{% enddocs %}

{% docs fact_deel_it_bookings__industry_l1_top_20 %}
Industry classification limited to top 20 industries by TCV. If the customer's industry is not in the top 20, this field shows 'Other'.
{% enddocs %}

{% docs fact_deel_it_bookings__initial_term %}
Initial contract term length in months for this booking.
{% enddocs %}

{% docs fact_deel_it_bookings__partner_organization_id %}
Unique identifier for the partner organization, if this customer was acquired through a partner channel.
{% enddocs %}

{% docs fact_deel_it_bookings__deel_customer_type %}
Type of Deel customer (e.g., 'Direct', 'Partner', 'Reseller').
{% enddocs %}

{% docs fact_deel_it_bookings__onboarding_specialist_owner %}
Name of the onboarding specialist responsible for this customer's onboarding process.
{% enddocs %}

{% docs fact_deel_it_bookings__customer_success_owner %}
Name of the customer success manager responsible for this customer account.
{% enddocs %}

{% docs fact_deel_it_bookings__account_executive_owner %}
Name of the account executive responsible for this customer account.
{% enddocs %}
