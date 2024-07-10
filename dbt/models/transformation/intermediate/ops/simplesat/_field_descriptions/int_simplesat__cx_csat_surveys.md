
# int_simplesat__cx_csat_surveys

{% docs int_simplesat_cx_csat_surveys__is_converted_customer %}
Yes if customer changed sentiments between NPS Surveys. Flags if a customer changed their sentiment from Positive to Negative/Neutral or from Negative/Neutral to Positive
{% enddocs %}

{% docs int_simplesat_cx_csat_surveys__agent_resolution %}
yes if agents Resolved the issue according to the Customer Survey
{% enddocs %}

{% docs int_simplesat_hrx_nps_surveys__user_category_based_on_support_tickets_count_to_date %}
Customer Custom Category based on how often they interact with the support team before submitting the Survey
{% enddocs %}

{% docs int_simplesat_hrx_nps_surveys__survey_cohort %}
This field represents the month of the cohort in quarters. It specifies the duration (in months) that has passed since the start of the cohort. Possible values include '3 months', '6 months', '9 months', '12 months', '15 months', '21 months', '24 months', '33 months', '36 months', and so on.
{% enddocs %}

{% docs int_simplesat_hrx_nps_surveys__cohort_category %}
This field categorizes the surveys based on specific criteria. The categories are as follows:
1. '1 - onboarding' if the survey name contains 'onboarding'.
2. '2 - 3 months' if the survey name contains 'quarterly' and the survey cohort is '3 months'.
3. '3 - 6 months' if the survey name contains 'quarterly' and the survey cohort is '6 months'.
4. '4 - 9 months' if the survey name contains 'quarterly' and the survey cohort is '9 months'.
5. '5 - 12 months' if the survey name contains 'quarterly' and the survey cohort is '12 months'.
6. '6 - 1-2 years' if the survey name contains 'quarterly' and the survey cohort is between '15 months' and '21 months'.
7. '7 - 2-3 years' if the survey name contains 'quarterly' and the survey cohort is between '24 months' and '33 months'.
8. '8 - 3+ years' if the survey name contains 'quarterly' and the survey cohort is '36 months' or more.
{% enddocs %}