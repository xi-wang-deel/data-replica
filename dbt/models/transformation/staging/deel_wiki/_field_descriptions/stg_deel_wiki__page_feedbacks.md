# stg_deel_wiki__page_feedbacks

{% docs stg_deel_wiki__page_feedbacks__page_feedback_id %}
The unique identifier for each feedback entry on a page. This field is used to distinguish between different feedback records.
{% enddocs %}

{% docs stg_deel_wiki__page_feedbacks__page_id %}
The unique identifier of the page to which the feedback is related. This helps in associating the feedback with the specific page.
{% enddocs %}

{% docs stg_deel_wiki__page_feedbacks__user_id %}
The unique identifier of the user who provided the feedback. This field links the feedback to the particular user who submitted it.
{% enddocs %}

{% docs stg_deel_wiki__page_feedbacks__feedback_resolution %}
Indicates the status of the feedback resolution, such as whether the feedback has been addressed, is pending, or resolved. This helps in tracking the resolution progress.
{% enddocs %}

{% docs stg_deel_wiki__page_feedbacks__feedback_status %}
Represents the current status of the feedback, such as open, closed, or in progress. This field is used to track the lifecycle of the feedback.
{% enddocs %}

{% docs stg_deel_wiki__page_feedbacks__page_feedback %}
The actual content of the feedback provided by the user. This field contains the textual feedback or comments from the user regarding the page.
{% enddocs %}

{% docs stg_deel_wiki__page_feedbacks__page_feedback_rating %}
A numerical rating provided by the user along with their feedback. This rating is usually on a predefined scale (e.g., 1 to 5 stars) to indicate the user's satisfaction level.
{% enddocs %}

{% docs stg_deel_wiki__page_feedbacks__page_feedback_created_at %}
The timestamp indicating when the feedback was created. This helps in understanding the timeframe when the feedback was submitted.
{% enddocs %}

{% docs stg_deel_wiki__page_feedbacks___fivetran_synced %}
A timestamp indicating the last time this record was synchronized by Fivetran. This field is used for tracking the data sync process.
{% enddocs %}