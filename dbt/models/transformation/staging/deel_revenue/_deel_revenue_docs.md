{% docs deel_revenue__revenue_stream_id %}
Revenue stream ID reference of a respective revenue 
{% enddocs %}

{% docs deel_revenue__revenue_stream %}
Identification name of the revenue stream 
{% enddocs %}

{% docs deel_revenue__revenue_category %}
Revenue category of a respective revenue. The granularity of revenue is under revenue stream and they are grouped under revenue category, that's the same one used on BoD presentation
{% enddocs %}

{% docs deel_revenue__created_at %}
Timestamp of when this register was created
{% enddocs %}

{% docs deel_revenue__updated_at %}
Timestamp of when this register was updated
{% enddocs %}

{% docs deel_revenue__revenue_entry_id %}
Revenue entry id reference
{% enddocs %}

{% docs deel_revenue__revenue_key %}
Key created by dev to reference revenue in unique values without duplicates
{% enddocs %}

{% docs deel_revenue__recognition_date %}
Recognition date of a specific revenue. We need to filter by Recognition type and select between Sales and Finance
{% enddocs %}

{% docs deel_revenue__currency %}
Currency used for the revenue recognition
{% enddocs %}

{% docs deel_revenue__revenue_in_local_currency %}
The original amount used for revenue recognition 
{% enddocs %}

{% docs deel_revenue__revenue_in_usd %}
The USD amount used for revenue recognition
{% enddocs %}

{% docs deel_revenue__recognition_type %}
Revenue entry recognition type (Finance/Sales)
{% enddocs %}

{% docs deel_revenue__organization_id %}
ID to reference the organization
{% enddocs %}

{% docs deel_revenue__revenue_stream_category_id %}
ID reference used for revenue categories
{% enddocs %}

{% docs deel_revenue__general_description %}
Description of the revenue stream
{% enddocs %}

{% docs deel_revenue__pricing_description %}
Description of the pricing of the revenue stream
{% enddocs %}

{% docs deel_revenue__is_saas %}
Boolean field to identify SaaS Revenues
{% enddocs %}

{% docs deel_revenue__is_mrr %}
Boolean field to identify MRR revenues
{% enddocs %}

{% docs deel_revenue__is_arr %}
Boolean field to identify ARR revenues
{% enddocs %}

{% docs deel_revenue__invoice_id %}
Invoice ID source from the revenue 
{% enddocs %}

{% docs deel_revenue__amount_usd %}
Amount of revenue also known as revenue_in_usd from fact_revenues 
{% enddocs %}

{% docs deel_revenue__actual_revenue_date %}
Actual revenue recognition date from fact_revenues 
{% enddocs %}

{% docs deel_revenue__shifted_revenue_date %}
New revenue recognition date requested by executive stakeholders
{% enddocs %}

{% docs deel_revenue__jira_ticket %}
Jira ticket ID where the documentation regarding the revenue shift is stored
{% enddocs %}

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

{% docs stg_deel_revenue__business_unit %}
Main aggregation of revenue stream based on the business unit. It can be allocated in:
- EOR
- Contractor
- Financial Services
- Payroll
- Mobility
- HRIS/People Software
- Incubation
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
