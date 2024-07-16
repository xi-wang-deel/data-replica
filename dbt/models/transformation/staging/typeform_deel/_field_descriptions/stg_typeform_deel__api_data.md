{% docs stg_typeform_deel_api_data__unique_record_id %}
Unique record ID for each answer per survey response.
{% enddocs %}

{% docs stg_typeform_deel_api_data__survey_id %}
ID for unique survey response.
{% enddocs %}

{% docs stg_typeform_deel_api_data__organization_id %}
Organization ID from Deel Platform.
{% enddocs %}

{% docs stg_typeform_deel_api_data__entity_id %}
Entity ID from Deel Platform.
{% enddocs %}

{% docs stg_typeform_deel_api_data__profile_id %}
Profile ID from Deel Platform.
{% enddocs %}

{% docs stg_typeform_deel_api_data__question_id %}
ID for each question type.
{% enddocs %}

{% docs stg_typeform_deel_api_data__answer_id %}
ID for each answer type.
{% enddocs %}

{% docs stg_typeform_deel_api_data__endpoint %}
ID for each survey type.
{% enddocs %}

{% docs stg_typeform_deel_api_data__answer_type %}
Format for answer value.
* opinion_scale
* long_text
* email
{% enddocs %}

{% docs stg_typeform_deel_api_data__answer_type_category %}
Categorizing the answer formats.
* opinion_scale - number
* long_text - text
* email - email
{% enddocs %}

{% docs stg_typeform_deel_api_data__survey_type %}
CS readable title per survey endpoint.
{% enddocs %}

{% docs stg_typeform_deel_api_data__profile_email %}
Email for the profile ID from Deel platform.
{% enddocs %}

{% docs stg_typeform_deel_api_data__obm_email %}
Email for the onboarding manager that was assigned to the account.
{% enddocs %}

{% docs stg_typeform_deel_api_data__csm_email %}
Email for the customer success manager that was assigned to the account.
{% enddocs %}

{% docs stg_typeform_deel_api_data__manager_email %}
Coalesce to either show OBM or CSM email.
{% enddocs %}

{% docs stg_typeform_deel_api_data__manager_type %}
Displays whether the OBM or CSM email is present for a survey record.
{% enddocs %}

{% docs stg_typeform_deel_api_data__answer_value %}
The answer submission from the survey record.
{% enddocs %}

{% docs stg_typeform_deel_api_data__answer_value_text %}
All answers where the type is text.
{% enddocs %}

{% docs stg_typeform_deel_api_data__answer_value_numeric %}
Only displaying for cases where the answer is a type number. These can have aggregations done in Looker.
{% enddocs %}

{% docs stg_typeform_deel_api_data__submitted_at %}
Timestamp that the survey record was submitted.
{% enddocs %}

{% docs stg_typeform_deel_api_data__updated_at %}
The timestamp that the survey last had an update in our DB.
{% enddocs %}

{% docs stg_typeform_deel_api_data__country_answer %}
Answers submitted on questions IDs - Z4UkPtMbLFfX, KG11A6BEAL5n. This is for GP CSAT surveys, where we send surveys for 4th and 6th month phases.

This is utilized to perform a join back to the Vitally Projects data.
{% enddocs %}

{% docs stg_typeform_deel_api_data__country_name %}
This field is for storing the country name provided per survey ID, so each answer on the survey has an associated country name.
{% enddocs %}
