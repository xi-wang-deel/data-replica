# stg_deel_revenue__revenue_streams

{% docs stg_deel_revenue__revenue_stream_id %}
Identifier of a revenue stream. This is the primary key of this table
{% enddocs %}

{% docs stg_deel_revenue__revenue_stream %}
Old revenue stream name, will be deprecated in the future with revenue service 
{% enddocs %}

{% docs stg_deel_revenue__description %}
Description of the revenue stream provided by product teams
{% enddocs %}

{% docs stg_deel_revenue__revenue_category %}
Aggregation about which category this revenue stream belongs
{% enddocs %}

{% docs stg_deel_revenue__bod_revenue_category %}
Aggregation provided by directors to be used in BoD reports
{% enddocs %}

{% docs stg_deel_revenue__revenue_type %}
Old revenue type field where a revenue stream can be individual or company. Will be deprecated in the future by new revenue type
{% enddocs %}

{% docs stg_deel_revenue__is_saas %}
Monthly recurrent revenue indicated by the sales team to be part of Churn Model. Will be deprecated in the future by new revenue type field
{% enddocs %}

{% docs stg_deel_revenue__active %}
Boolean indicating if this is an active revenue stream
{% enddocs %}

{% docs stg_deel_revenue__is_mrr %}
Field indicating if this revenue stream is monthly recurrent defined by finance
{% enddocs %}

{% docs stg_deel_revenue__is_arr %}
Field indicating if this revenue stream is annual recurrent defined by finance
{% enddocs %}

{% docs stg_deel_revenue__valid_from %}
Start date of this revenue stream
{% enddocs %}

{% docs stg_deel_revenue__valid_to %}
End date of when this revenue stream was/will be deactivated. 
{% enddocs %}


{% docs stg_deel_revenue__is_recurring %}
Boolean field identifying the recurring revenues to be used on ARR calculation  
{% enddocs %}

{% docs stg_deel_revenue__business_unit %}
Main aggregation of revenue stream based on the business unit. It can be allocated in:
- EOR
- Contractor
- Financial Services
- Payroll
- Mobility
- HRIS/People Software
- Others
{% enddocs %}

{% docs stg_deel_revenue__new_revenue_type  %}
New revenue type describes how this revenue streams works. The values are: 
- Payment Processing
- Services
- SaaS Subscription
- FX
- Revenue Share
- Client funds Interests
- Other{% enddocs %}

{% docs stg_deel_revenue__new_revenue_stream  %}
New revenue stream name defined by business controls
{% enddocs %}

{% docs stg_deel_revenue__is_manual  %}
Boolean field identifying if that revenue streams comes from Finance manual sources
{% enddocs %}

{% docs stg_deel_revenue__revenue_stream_code %}
Revenue stream name with underscores 
{% enddocs %}

{% docs stg_deel_revenue__recognition_date_source %}
Source of the recognition date. It can be invoice issued date, service report period, cycle end date, etc   
{% enddocs %}

{% docs stg_deel_revenue__is_unrealized_commitment_fee %}
Indicating if the revenue stream is an Unrealized Commitment Fee
{% enddocs %}

{% docs stg_deel_revenue__is_ready_to_switch %}
True when the revenue is ready to be reported under line items
{% enddocs %}
