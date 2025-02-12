
{% docs stg_vitally_deel_notes__note_id %}
Vitally's unique ID for the Note
{% enddocs %}

{% docs stg_vitally_deel_notes__account_id %}
The ID of the Vitally Account to associate the Note with. Not to be confused with an External ID, this is the Vitally Account ID
{% enddocs %}

{% docs stg_vitally_deel_notes__category_id %}
The ID of the Vitally Note Category the Note belongs to
{% enddocs %}

{% docs stg_vitally_deel_notes__author_id %}
The ID of the Vitally Admin who is assigned the object
{% enddocs %}

{% docs stg_vitally_deel_notes__vitally_link %}
External link to view the object in the Vitally UI
{% enddocs %}

{% docs stg_vitally_deel_notes__subject %}
The subject or title of the object
{% enddocs %}

{% docs stg_vitally_deel_notes__note %}
The text body of the object, may include HTML
{% enddocs %}

{% docs stg_vitally_deel_notes__stage %}
CSQL stage pulled from the vitally.custom.stage field in Vitally
{% enddocs %}

{% docs stg_vitally_deel_notes__false_handoff_reason %}
String value pulled from the vitally.custom.falseHandoffReason field in Vitally
{% enddocs %}

{% docs stg_vitally_deel_notes__note_saas_drop_reason %}
Reason selected for custom field - vitally.custom.reasonForDropInSaaS
{% enddocs %}

{% docs stg_vitally_deel_notes__note_saas_drop_reason_details %}
Reason details entered into custom field - vitally.custom.detailedReasonDropInSaaSRevenue
{% enddocs %}

{% docs stg_vitally_deel_notes__number_of_eors %}
Forecasted EORs to off-board, pulled from the vitally.custom.ofEoRsMovingToEntity field in Vitally
{% enddocs %}

{% docs stg_vitally_deel_notes__is_qbr_declined %}
TRUE if the business review note has a value of true for custom field, vitally.custom.declinedQbrMeeting  
{% enddocs %}

{% docs stg_vitally_deel_notes__offboarding_date %}
Date value pulled from the vitally.custom.offBoardingDate field in Vitally
{% enddocs %}

{% docs stg_vitally_deel_notes__note_date %}
The date-time of when the Note was created
{% enddocs %}

{% docs stg_vitally_deel_notes__completed_date %}
Displays the note_date (due_date) if the note_date is prior to the current date. Under the assumption that notes are rescheduled when incomplete.
{% enddocs %}

{% docs stg_vitally_deel_notes__created_at %}
Datetime the Note was created
{% enddocs %}

{% docs stg_vitally_deel_notes__updated_at %}
Datetime the Note was last updated
{% enddocs %}

{% docs stg_vitally_deel_notes__archived_at %}
Datetime the Note was deleted
{% enddocs %}

{% docs stg_vitally_deel_notes__dbt_updated_at %}
Timestamp that the record was last updated in our database.
{% enddocs %}

{% docs stg_vitally_deel_notes__traits %}
A key-value JSON object of custom note traits. See below for more details.
{% enddocs %}

{% docs stg_vitally_deel_notes__tags %}
An array of string tags to associate to the note
{% enddocs %}

{% docs stg_vitally_deel_notes__note_outcome %}
Outcome of collaboration with client captured in the vitally.custom.outcome field
{% enddocs %}

{% docs stg_vitally_deel_notes__note_integrations_recommended %}
Array of recommended integrations captured in the vitally.custom.integrationsRecommended field
{% enddocs %}
