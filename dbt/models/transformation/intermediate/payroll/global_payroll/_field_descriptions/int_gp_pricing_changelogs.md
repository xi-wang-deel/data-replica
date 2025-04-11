# int_gp_pricing_changelogs

{% docs int_gp_pricing_changelogs__pricing_changelog_id %}
Data source unique key. Store at organization level the pricing change
{% enddocs %}

{% docs int_gp_pricing_changelogs__breakpoint %}
JSON field to be transformed downstream. It stores the platform fee, leaver fee and starter fee for different range of contracts
{% enddocs %}

{% docs int_gp_pricing_changelogs__effective_from %}
Timestamp when the pricing values becomes valid.
For entities without a first pricing record from the data source, a new line has been added in the logic to be the first actual pricing with effective_from = 1970-01-01 00:00:00
{% enddocs %}

{% docs int_gp_pricing_changelogs__effective_to %}
Timestamp when the pricing values becomes invalid.
The current pricing will store 2999-01-01 00:00:00 as effective_to timestamp
{% enddocs %}

{% docs int_gp_pricing_changelogs__pricing_order %}
Order of pricing creation by entity
{% enddocs %}

{% docs int_gp_pricing_changelogs__treasury_fee %}
JSON field with treasury fee to be transformed downstream
{% enddocs %}

{% docs int_gp_pricing_changelogs__unique_key %}
Table Unique Key. It is the concat of order of pricing per entity and entity ID
{% enddocs %}
