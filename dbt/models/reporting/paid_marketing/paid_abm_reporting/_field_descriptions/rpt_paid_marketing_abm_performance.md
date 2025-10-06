# rpt_paid_marketing_abm_performance
{% docs reporting_paid_marketing_rpt_paid_marketing_abm_performance__unique_key %}
Hash of traffic_date, platform_source, marketing_program, campaign_name + account_name, the grain of the 
paid_marketing_performance model
{% enddocs %}

{% docs reporting_paid_marketing_rpt_paid_marketing_abm_performance__reporting_date %}
On the platform side: the date of an ad impression. On Deel's side: the date of a marketing touchpoint
{% enddocs %}

{% docs reporting_paid_marketing_rpt_paid_marketing_abm_performance__traffic_source %}
On the platform side: the source representing and ad network (e.g. linkedin)
{% enddocs %}

{% docs reporting_paid_marketing_rpt_paid_marketing_abm_performance__marketing_program %}
On the platform side: the medium representing and ad network (e.g. paid-search)
{% enddocs %}

{% docs reporting_paid_marketing_rpt_paid_marketing_abm_performance__campaign_join_key %}
On the platform side: doc("reporting_paid_marketing_rpt_int_paid_platforms_abm__tm_campaign")
{% enddocs %}

{% docs reporting_paid_marketing_rpt_paid_marketing_abm_performance__account_name %}
Name of the account
{% enddocs %}