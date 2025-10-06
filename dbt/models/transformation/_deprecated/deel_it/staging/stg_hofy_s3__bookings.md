A{% docs stg_hofy_s3__reporting_quarter %}
The Hofy quarter in which the reporting_date falls
{% enddocs %}

{% docs stg_hofy_s3__tcv_source_type %}
For TCV sources where we know the exact booking date use that, otherwise use the invoice date
{% enddocs %}

{% docs stg_hofy_s3__cohort_start_date %}
The date based cohort in which this organization placed its first order, given as the date of the first day in that quarter
{% enddocs %}

{% docs stg_hofy_s3__usd_tcv %}
Total TCV booked by this organization on this date in USD
{% enddocs %}

{% docs stg_hofy_s3__attainment_multiplier %}
Product dependent multiplier applied to convert tcv to attainment
{% enddocs %}

{% docs stg_hofy_s3__attainment_billing_uplift %}
Percent adjustment on the attainment of rentals and addons billed annually or upfront
{% enddocs %}

{% docs stg_hofy_s3__attainment_usd %}
The attainment value of this contract or invoice for commission purposes in USD
{% enddocs %}

{% docs stg_hofy_s3__account_executive_owner %}
The account exec owning the customer. Note that AEs typically hand over clients to Account Managers after an initial onboarding.
{% enddocs %}

{% docs stg_hofy_s3__billing_entity_country_name %}
The full name for the country where the billing entity for this booking is based
{% enddocs %}

{% docs stg_hofy_s3__billing_entity_default_country_name %}
The full name for the country where the parent billing entity for this booking is based
{% enddocs %}

{% docs stg_hofy_s3__billing_entity_default_country_region %}
The legacy Hofy Region (UK, US, EU, ROW) for the country where the parent billing entity for this booking is based
{% enddocs %}

{% docs stg_hofy_s3__billing_entity_region %}
The legacy Hofy Region (UK, US, EU, ROW) for the country where the billing entity for this booking is based
{% enddocs %}

{% docs stg_hofy_s3__bundle_type %}
Unbundled or Bundled. Prior to summer 2024 most customer bought Hofy contracts as "bundled" where services were included in the price. After that we migrated customers to the "unbundled" style where they could choose add on services (like extended warranty) a la carte.
{% enddocs %}

{% docs stg_hofy_s3__cohort_name %}
Monthly organization cohort start date as string suitable for chart labels
{% enddocs %}

{% docs stg_hofy_s3__contract_addon_id %}
Foreign key for contract addons like service and warranty packages
{% enddocs %}

{% docs stg_hofy_s3__contract_id %}
Primary key for the contract. Not all bookings are contracts so this field can be null.
{% enddocs %}

{% docs stg_hofy_s3__currency %}
Currency that the booking was originally made in.
{% enddocs %}

{% docs stg_hofy_s3__customer_acquisition_channel_l1 %}
Legacy Hofy acquisition channels https://www.notion.so/hofy/Customer-Acquisition-Channels-44fe65c5e7eb43168c1081deed08c99e?pvs=4
{% enddocs %}

{% docs stg_hofy_s3__customer_success_owner %}
Account manager name
{% enddocs %}

{% docs stg_hofy_s3__deel_customer_type %}
Whether this customer was Deel, a Deel referal, acquired through the Deel API or was none of these.
{% enddocs %}

{% docs stg_hofy_s3__end_user_country_code %}
ISO country code for the location of the end user. If the booking is not attributed to a user then this is null.
{% enddocs %}

{% docs stg_hofy_s3__end_user_country_name %}
Country name for the location of the end user. If the booking is not attributed to a user then this is null.
{% enddocs %}

{% docs stg_hofy_s3__end_user_region %}
Legacy Hofy region for the location of the end user. If the booking is not attributed to a user then this is null.
{% enddocs %}

{% docs stg_hofy_s3__first_order_date %}
Date of first order placed by this organization
{% enddocs %}

{% docs stg_hofy_s3__fx_rate_date %}
Date of the currency conversion for this booking
{% enddocs %}

{% docs stg_hofy_s3__fx_rate_to_usd %}
FX rate from original booking currency to USD on the fx rate date
{% enddocs %}

{% docs stg_hofy_s3__handover_date %}
Legacy field showing when a customer was handed over from the Account Exec to the account managment team. Defaults to 3 months.
{% enddocs %}

{% docs stg_hofy_s3__hofy_account_owner %}
The current employee owning this customer. Can change over time as the customer moves through the lifecycle.
{% enddocs %}

{% docs stg_hofy_s3__hofy_opportunity_owner %}
The original employee who owned the customer opportunity.
{% enddocs %}

{% docs stg_hofy_s3__hofy_sales_territory %}
Salesforce territory for the original opportunity.
{% enddocs %}

{% docs stg_hofy_s3__industry_l1 %}
Organization industry categorization according to Cognism.
{% enddocs %}

{% docs stg_hofy_s3__industry_l1_top_20 %}
Organization industry categorization according to Cognism, filtered to top 20 and "other" values for pretty charts.
{% enddocs %}

{% docs stg_hofy_s3__initial_term %}
How long in months this initial booking covered. E.g. a 2 year rental would have a term of 24. Purchases and other one off payments get a value of 1.
{% enddocs %}

{% docs stg_hofy_s3__invoice_entry_id %}
Foreign key for the invoice entry for this booking. For some booking types (especially custom one off services) the only data point we get for who / what / when / revenue is what shows in the invoice entries.
{% enddocs %}

{% docs stg_hofy_s3__is_deel %}
Boolean to filter out bookings from Deel itself (not referals or API customers)
{% enddocs %}

{% docs stg_hofy_s3__is_shipment_from_hofy_warehouse %}
Whether this booking involved a shipment from hofy warehouse, included partner run warehouses.
{% enddocs %}

{% docs stg_hofy_s3__is_shipment_from_main_hofy_warehouse %}
Whether this booking involved a shipment from one of the three warehouses directly managed by hofy staff.
{% enddocs %}

{% docs stg_hofy_s3__is_shipment_warehouse_in_core_country %}
Whether this booking involved a shipment from a warehouse in a Core Country - mainly US, UK and EU.
{% enddocs %}

{% docs stg_hofy_s3__is_within_org_first_3_months %}
Whether this booking occured within the first 3 months of this customer organizations time on the platform.
{% enddocs %}

{% docs stg_hofy_s3__new_or_expansion_tcv %}
Whether this booking was from a new customer, or an existing customer. Currently defined as within 3 months of signup, though historically it meant whether the org was managed by an AE or an AM at the time.
{% enddocs %}

{% docs stg_hofy_s3__onboarding_specialist_owner %}
If a member of the customer success team was assigned to the onboarding, who was it.
{% enddocs %}

{% docs stg_hofy_s3__org_decile_all_time %}
Bucket showing which decile this org belongs to based on TCV spend. 
{% enddocs %}

{% docs stg_hofy_s3__org_decile_monthly %}
Bucket showing which decile this org belongs to based on TCV spend, limited to the month within which this booking was made.
{% enddocs %}

{% docs stg_hofy_s3__partner_organization_id %}
If this organization was referred by a partner organization, what was their org id.
{% enddocs %}

{% docs stg_hofy_s3__payment_schema %}
How did this customer choose to pay - upfront, annual, monthly and deposit. Can also be Invoiced, which means we don't offer payment schemas for that product line.
{% enddocs %}

{% docs stg_hofy_s3__product_type %}
Top level product type - Equipment, Services, Platform, or other.
{% enddocs %}

{% docs stg_hofy_s3__purchase_contract_id %}
If this booking was for a purchase, the foreign key for that purchase contract.
{% enddocs %}

{% docs stg_hofy_s3__recurring_vs_one_off %}
Whether the booking automatically recurs.
{% enddocs %}

{% docs stg_hofy_s3__rental_contract_id %}
If this booking was for a rental, the foreign key for that rental contract.
{% enddocs %}

{% docs stg_hofy_s3__reporting_month %}
The calendar month on which the booking was made.
{% enddocs %}

{% docs stg_hofy_s3__reporting_quarter_reverse_age %}
How many quarters ago this booking was made, used for pretty charts.
{% enddocs %}

{% docs stg_hofy_s3__reporting_type %}
Top level reporting type (similar to revenue streams) - rental, purchase, add on, invoiced types.
{% enddocs %}

{% docs stg_hofy_s3__salesforce_account_id %}
If the organization came through salesforce (API customers do not) then the FK for that account.
{% enddocs %}

{% docs stg_hofy_s3__shipment_type %}
If something was shipped for this booking, was it a delivery (by us / our couriers) or was it drop shipped.
{% enddocs %}

{% docs stg_hofy_s3__shipment_warehouse_country_name %}
Country name of the warehouse from which is was shipped.
{% enddocs %}

{% docs stg_hofy_s3__shipment_warehouse_country_region %}
Legacy hofy Region name of the warehouse from which is was shipped.
{% enddocs %}

{% docs stg_hofy_s3__shipment_warehouse_name %}
Name of the warehouse from which is was shipped.
{% enddocs %}

{% docs stg_hofy_s3__shipment_warehouse_type %}
Whether the warehouse was hofy main (we own and run it ourselves), hofy partner (someone else runs it on our behalf)
{% enddocs %}

{% docs stg_hofy_s3__supplier_name %}
Who did Hofy buy this item from in the first place.
{% enddocs %}

{% docs stg_hofy_s3__tcv %}
Total Contract Value. The booked value of the total contract over its lifespan.
{% enddocs %}

{% docs stg_hofy_s3__tcv_discount_usd %}
How much discount we gave the customer in USD
{% enddocs %}

{% docs stg_hofy_s3__tcv_usd %}
Total booked TCV in USD
{% enddocs %}
