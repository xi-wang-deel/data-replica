# rpt_cs_reporting_tool_usage

{% docs rpt_cs_reporting_tool_usage__unique_key %}
Unique key of the model, consisting of Reporting Month & Organization ID.
{% enddocs %}

{% docs rpt_cs_reporting_tool_usage__reporting_month %}
Month of the report.
{% enddocs %}

{% docs rpt_cs_reporting_tool_usage__is_high_value_client %}
Flag used to determine whether or not the client is considered "high value" (when sorting clients by descending ARR and running a cumulative sum, the client is within the "top" 80% of the revenue).
{% enddocs %}

{% docs rpt_cs_reporting_tool_usage__reporting_usage_level %}
Indicates the level of usage of the Reporting Tool:
* Low Usage: less than 10 times per month;
* Medium Usage: 10 - 49 times per month;
* High Usage: more than 49 times per month.
{% enddocs %}

{% docs rpt_cs_reporting_tool_usage__arr_usd %}
SaaS revenue of the organization in the Reporting Month, multiplied by 12 (months).
{% enddocs %}

{% docs rpt_cs_reporting_tool_usage__dashboard_usage %}
Number of times a dashboard was used.
{% enddocs %}

{% docs rpt_cs_reporting_tool_usage__custom_data_report_usage %}
Number of times a custom data report was used.
{% enddocs %}

{% docs rpt_cs_reporting_tool_usage__reporting_usage %}
Number of times the Reporting Tool was used (Dashboard Usage + Custom Data Report Usage).
{% enddocs %}