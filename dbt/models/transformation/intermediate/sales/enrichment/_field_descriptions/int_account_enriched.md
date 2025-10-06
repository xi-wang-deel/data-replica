# int_account_enriched

{% docs int_account_enriched__account_user_lifecycle_status %}
Indicates whether the account user was classified as `new` or `existing` at the time of the creation.
A user is considered `existing` if their account generated revenue within the 6 months preceding the user's creation; otherwise, they are classified as `new`.
{% enddocs %}

{% docs int_account_enriched__company_size_segment %}
Company size data based on the following criteria:
* sub_segment_enriched = `SMB1`, use `1. Lower SMB: 1-50`
* sub_segment_enriched = `SMB2`, use `2. Upper SMB: 51-200`
* sub_segment_enriched = `MM`, use `3. MM: 201-2000`
* sub_segment_enriched in (`2000+`, `ENT`), use `4. Ent: 2000+`
* otherwise `No SF Data`
{% enddocs %}