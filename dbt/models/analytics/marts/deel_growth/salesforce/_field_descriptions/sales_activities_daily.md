# sales_activities_daily

{% docs sales_activities_daily__unique_key %}
Unique key for this model (composed of activity date and owner id)
{% enddocs %}

{% docs sales_activities_daily__user_id %}
Identifier for a user (Deel employee) in Salesforce
{% enddocs %}

{% docs sales_activities_daily__closed_lost_arr_forecast %}
The sum of ARR forecasts for all closed lost opportunities
{% enddocs %}

{% docs sales_activities_daily__closed_won_arr_forecast %}
The sum of ARR forecasts for all closed won opportunities
{% enddocs %}

{% docs sales_activities_daily__quantity %}
The sum of quantity for the product in question, for all opportunities
{% enddocs %}

{% docs sales_activities_daily__total_price %}
The sum of unit price for the product in question, for all opportunities
{% enddocs %}

{% docs sales_activities_daily__num_calls %}
Total number of calls made, according to the Salesforce Task object
{% enddocs %}

{% docs sales_activities_daily__num_calls_answered %}
Total number of calls where duration is set, according to the Salesforce Task object
{% enddocs %}

{% docs sales_activities_daily__num_demos %}
Total number of demos, according to the Salesforce Task object
{% enddocs %}

{% docs sales_activities_daily__num_emails %}
Total number of demos, according to the Salesforce Task object
{% enddocs %}

{% docs sales_activities_daily__num_stage_opportunities %}
For each day, the number of opportunities the owner in question had in that stage. For example, 
num_evaluation_opportunities = 10 means that the opportunity owner for that row had 10 opportunities with stage_name = 
'Evaluation' on the day for that row
{% enddocs %}

{% docs sales_activities_daily__num_opportunities_closed_lost %}
The number of opportunities that were Closed Lost, but Opportunity Close Date
{% enddocs %}

{% docs sales_activities_daily__num_opportunities_closed_won %}
The number of opportunities that were Closed Won, but Opportunity Close Date
{% enddocs %}

{% docs sales_activities_daily__num_opportunities_created %}
The number of opportunities created, by Opportunity Created At::Date
{% enddocs %}

{% docs sales_activities_daily__num_opportunities_sales_qualified %}
The number of opportunities that were qualified by our sales team, by Sales Qualified Date
{% enddocs %}

{% docs sales_activities_daily__realized_revenue %}
"Revenue from the platform attributed to the opportunity. Cannot be higher than the sum of ARR forecast for the 
opportunity"
{% enddocs %}

{% docs sales_activities_daily__arr_pipeline %}
For each day, the sum of ARR for opportunities in that stage. For example, total_evaluation_arr_pipeline = 1000
means that the sum of ARR for all opportunities under the owner for that row where stage_name = 
'Evaluation' adds up to $1000
{% enddocs %}

{% docs sales_activities_daily__activity_date %}
"The date when the activity happened. Note: for Events, this is the date of the created_at timestamp, but the Task 
object has its own field (also called activity_date) which is used here, and can deviate from created_at"
{% enddocs %}
