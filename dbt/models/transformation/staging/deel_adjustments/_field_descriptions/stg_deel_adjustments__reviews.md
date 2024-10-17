
# stg_deel_adjustments__reviews

{% docs stg_deel_adjustments__reviews__adjustment_id %}
FK to adjustments.
{% enddocs %}

{% docs stg_deel_adjustments__reviews__id %}
Sequential primary key for the table.
{% enddocs %}

{% docs stg_deel_adjustments__reviews__reviewer_profile_id %}
Id of user profile that created this review. External reference to public.profile.id.
In many cases we have more than one reviewer per adjustment ID. This means in our join to adjustments X reviews, we take the latest review record
{% enddocs %}

{% docs stg_deel_adjustments__reviews__reason %}
Reason of review, used when declining.
{% enddocs %}

{% docs stg_deel_adjustments__reviews__status %}
Indicates if this review is an approval or declining.
{% enddocs %}

{% docs stg_deel_adjustments__reviews__created_at %}
Timestamp of when the record was created.
{% enddocs %}

{% docs stg_deel_adjustments__reviews__deleted_at %}
Timestamp of when the record was soft deleted.
{% enddocs %}
