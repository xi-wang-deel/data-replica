# int_marketing_ads

{% docs int_marketing_ads__unique_key %}
Surrogate key of ad, campaign, source and marketing program. The unique identifier for our ads.
{% enddocs %}

{% docs int_marketing_ads__ad_name %}
The name of the ads used to identify and join. This corresponds to the entity sent as `utm_content` across networks.
{% enddocs %}

{% docs int_marketing_ads__ad_stage %}
The stage of the ads lifecycle e.g., awareness, consideration etc.
{% enddocs %}

{% docs int_marketing_ads__ad_category %}
The category of ad extracted from the ad name, provides info about the product.
{% enddocs %}

{% docs int_marketing_ads__ad_type %}
The type/format of the ad e.g., video, display, podcast etc.
{% enddocs %}

{% docs int_marketing_ads__ad_details %}
Additional descriptive details about the ad that assist in identifying.
It contains creative name and other details of the ad.
{% enddocs %}

{% docs int_marketing_ads__ad_language %}
The language of the ads content.
{% enddocs %}

{% docs int_marketing_ads__ad_creative_name %}
The specific creative asset name or identifier for the ad.
{% enddocs %}

{% docs int_marketing_ads__ad_other_details %}
Other relevant metadata or details about the ad.
{% enddocs %}

{% docs int_marketing_ads__ad_other_details2 %}
Supplementary metadata or secondary details related to the ad.
{% enddocs %}

{% docs int_marketing_ads__ad_primary_product_code %}
Mapping of ad category to deel primary product codes.
{% enddocs %}

{% docs int_marketing_ads__ad_business_unit %}
Mapping of ad category to deel business unit.
{% enddocs %}

{% docs int_marketing_ads__consider_content_type %}
Custom mapping of ad consideration ad stage to types. 
{% enddocs %}
