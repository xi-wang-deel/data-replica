# stg_hofy_s3__catalogue_daily

{% docs stg_hofy_s3__catalogue_daily__product_id %}
ID for the product in the catalogue
{% enddocs %}

{% docs stg_hofy_s3__catalogue_daily__variant_id %}
ID for the variant in the catalogue. We think about the catalogue in terms of variants (what variants were offered on each day)
{% enddocs %}

{% docs stg_hofy_s3__catalogue_daily__country %}
Country for which this catalogue is valid. We offer different catalogues in different countries, in part because the customers have different needs and wants in different countries, and because we varying supply chains.
{% enddocs %}

{% docs stg_hofy_s3__catalogue_daily__date_day %}
Date on which this catalogue was available. We compute the available catalogue for each day for each country.
{% enddocs %}

{% docs stg_hofy_s3__catalogue_daily__product_brand %}
The brand of the product available
{% enddocs %}

{% docs stg_hofy_s3__catalogue_daily__product_category %}
The catalogue of the product available
{% enddocs %}

{% docs stg_hofy_s3__catalogue_daily__product_name %}
The name of the product available
{% enddocs %}

{% docs stg_hofy_s3__catalogue_daily__product_tier %}
The tier of the product available. We offer products at low medium and high tiers. So an Apple mac book pro would be high tier while a cheaper windows laptop might be low tier.
{% enddocs %}

{% docs stg_hofy_s3__catalogue_daily__sku %}
Stock keeping unit for the item. This is a public facing field. i.e. What is seen in the Hofy admin app. This maintains a 1:1 relationship with variant_id. 
{% enddocs %}

{% docs stg_hofy_s3__catalogue_daily__country_region %}
Region the country is in. For e.g. Ireland or Germany would be EEA. 
{% enddocs %}

{% docs stg_hofy_s3__catalogue_daily__is_core_country %}
Is a core country boolean. Typically, this is a place where we have a warehouse, which for now, are serving the core countries within the EEA, UK, and US. 
{% enddocs %}

