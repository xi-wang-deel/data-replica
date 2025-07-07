# stg_hofy_s3__variants

{% docs stg_hofy_s3__variants__id %}
Primary key for the variant
{% enddocs %}

{% docs stg_hofy_s3__variants__organization_id %}
Foreign key for the organization. Usually null, variants can have an organization ID when we want to mark a specific item as it's own variant. This happened when we track a customers device that wasnt procured from hofy.
{% enddocs %}

{% docs stg_hofy_s3__variants__product_id %}
Foreign key for the variants product
{% enddocs %}

{% docs stg_hofy_s3__variants__availability %}
Comma separated list of countries that this variant can be rented or purchased in
{% enddocs %}

{% docs stg_hofy_s3__variants__is_active %}
Whether this variant is still live in our system
{% enddocs %}

{% docs stg_hofy_s3__variants__is_commercial_catalogue %}
Whether this variant is in our commercial catalogue. These are the variants we offer to our customers based on their country. This is not true for customer procured devices and custom sourced items.
{% enddocs %}

{% docs stg_hofy_s3__variants__is_internal %}
Whether the variant is for internal system use only
{% enddocs %}

{% docs stg_hofy_s3__variants__is_refurbished %}
Whether the variant is a refurbished version, i.e. second hand and restored by us.
{% enddocs %}

{% docs stg_hofy_s3__variants__manufacturer_part_code %}
Free text field used by procurement to indicate custom sourced devices
{% enddocs %}

{% docs stg_hofy_s3__variants__organization_name %}
Name for the organization. Usually null, variants can have an organization name when we want to mark a specific item as it's own variant. This happened when we track a customers device that wasnt procured from hofy.
{% enddocs %}

{% docs stg_hofy_s3__variants__os %}
Operating system for the variant, null if not applicable
{% enddocs %}

{% docs stg_hofy_s3__variants__parent_product_category %}
Parent product catalogue for the variant
{% enddocs %}

{% docs stg_hofy_s3__variants__price_12_months_amount %}
Base price if rented for 12 months
{% enddocs %}

{% docs stg_hofy_s3__variants__price_12_months_currency %}
Currency for price_12_months_amount
{% enddocs %}

{% docs stg_hofy_s3__variants__price_24_months_amount %}
Base price if rented for 24 months
{% enddocs %}

{% docs stg_hofy_s3__variants__price_24_months_currency %}
Currency for price_24_months_amount
{% enddocs %}

{% docs stg_hofy_s3__variants__price_36_months_amount %}
Base price if rented for 36 months
{% enddocs %}

{% docs stg_hofy_s3__variants__price_36_months_currency %}
Currency for price_36_months_amount
{% enddocs %}

{% docs stg_hofy_s3__variants__price_6_months_amount %}
Base price if rented for 6 months
{% enddocs %}

{% docs stg_hofy_s3__variants__price_6_months_currency %}
Currency for price_6_months_amount
{% enddocs %}

{% docs stg_hofy_s3__variants__price_purchase_amount %}
Base price if purchased outright
{% enddocs %}

{% docs stg_hofy_s3__variants__price_purchase_currency %}
Currency for price_purchase_amount
{% enddocs %}

{% docs stg_hofy_s3__variants__unbundled_price_6_months_amount %}
Unbundled base price if rented for 6 months.
{% enddocs %}

{% docs stg_hofy_s3__variants__unbundled_price_6_months_currency %}
Currency for the unbundled base price if rented for 6 months.
{% enddocs %}

{% docs stg_hofy_s3__variants__unbundled_price_12_months_amount %}
Unbundled base price if rented for 12 months.
{% enddocs %}

{% docs stg_hofy_s3__variants__unbundled_price_12_months_currency %}
Currency for the unbundled base price if rented for 12 months.
{% enddocs %}

{% docs stg_hofy_s3__variants__unbundled_price_24_months_amount %}
Unbundled base price if rented for 24 months.
{% enddocs %}

{% docs stg_hofy_s3__variants__unbundled_price_24_months_currency %}
Currency for the unbundled base price if rented for 24 months.
{% enddocs %}

{% docs stg_hofy_s3__variants__unbundled_price_36_months_amount %}
Unbundled base price if rented for 36 months.
{% enddocs %}

{% docs stg_hofy_s3__variants__unbundled_price_36_months_currency %}
Currency for the unbundled base price if rented for 36 months.
{% enddocs %}

{% docs stg_hofy_s3__variants__unbundled_price_purchase_amount %}
Unbundled base price for outright purchase.
{% enddocs %}

{% docs stg_hofy_s3__variants__unbundled_price_purchase_currency %}
Currency for the unbundled base price for outright purchase.
{% enddocs %}

{% docs stg_hofy_s3__variants__product_brand %}
Brand of the variant e.g. apple
{% enddocs %}

{% docs stg_hofy_s3__variants__product_category %}
Product category of the variant e.g. laptop
{% enddocs %}

{% docs stg_hofy_s3__variants__product_is_active %}
Whether the product is currently active on our system
{% enddocs %}

{% docs stg_hofy_s3__variants__product_name %}
Product name for the variant
{% enddocs %}

{% docs stg_hofy_s3__variants__product_tier %}
Whether the product is low (budget), medium or high (premium) tier
{% enddocs %}

{% docs stg_hofy_s3__variants__recommended_retail_price_amount %}
RRP sourced from the manufacturer used as a basis for our pricing
{% enddocs %}

{% docs stg_hofy_s3__variants__recommended_retail_price_currency %}
Currency for recommended_retail_price_amount
{% enddocs %}

{% docs stg_hofy_s3__variants__sku %}
SKU code for the variant
{% enddocs %}

{% docs stg_hofy_s3__variants__variant_style %}
Text to explain how this variant is different from the product. E.g. Product might be a laptop spec, this would be the keyboard regionalisation
{% enddocs %}

{% docs stg_hofy_s3__variants__was_custom_sourced %}
Whether this item was custom sourced by our procurement team at the customer request
{% enddocs %}

{% docs stg_hofy_s3__variants__created_at %}
When this variant was created on our system
{% enddocs %}

{% docs stg_hofy_s3__variants__updated_at %}
When this variant was last updated on our system
{% enddocs %}

{% docs stg_hofy_s3__variants__allowed_acquisition_types %}
List of allowed acquisition types. I.e. can they purchase this variant only, or can they rent or BYOD too. 
{% enddocs %}

{% docs stg_hofy_s3__variants__allowed_rental_terms %}
List of rental periods that are allowed for this variant. E.g. 12 months, 24 months etc. 
{% enddocs %}

