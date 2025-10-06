# stg_salesforce_deel__quotes

{% docs stg_salesforce_deel_quotes__quote_id %}
Identifier for a quote, coming from Dealhub
{% enddocs %}

{% docs stg_salesforce_deel_quotes__quote_number %}
Quote number
{% enddocs %}

{% docs stg_salesforce_deel_quotes__quote_status %}
Status of a quote, possible values:
- Approved
- Draft
- Won
- Archived
- Recalled
- Rejected
- In Approval Process
- Expired
{% enddocs %}

{% docs stg_salesforce_deel_quotes__quote_agreement_term %}
How long the quote is valid for, in years (e.g. "1 Year")
{% enddocs %}

{% docs stg_salesforce_deel_quotes__quote_agreement_term_years %}
Numeric value extracted from quote_agreement_term, representing the number of years
{% enddocs %}

{% docs stg_salesforce_deel_quotes__currency_code %}
Currency code for the quote (e.g. USD, EUR, GBP)
{% enddocs %}

{% docs stg_salesforce_deel_quotes__discount_justification %}
Free text field to motivate why a specific discount was given
{% enddocs %}

{% docs stg_salesforce_deel_quotes__discount_rationale %}
The reason a discount was given:
- No discount offered
- Competitive Pressure
- Volume
- Other
- Locking in existing pricing (no additional discount)
- Cross Sell
- Partner Discount
{% enddocs %}

{% docs stg_salesforce_deel_quotes__quote_payment_frequency %}
Frequency of payments:
- Monthly Upfront
- Annual Upfront
- Monthly in Arrears
- Quarterly Upfront
- Semi-Annual Upfront
{% enddocs %}

{% docs stg_salesforce_deel_quotes__quote_payment_term %}
Payment term:
- 5 days
- 15 days
- 30 days
{% enddocs %}

{% docs stg_salesforce_deel_quotes__quote_discount %}
Total discount for a quote, expressed as a decimal percentage.
{% enddocs %}

{% docs stg_salesforce_deel_quotes__quote_owner_id %}
User ID of the quote's owner
{% enddocs %}

{% docs stg_salesforce_deel_quotes__quote_created_at %}
Time when the quote was created
{% enddocs %}

{% docs stg_salesforce_deel_quotes__quote_last_modified_at %}
Time when the quote was last modified
{% enddocs %}

{% docs stg_salesforce_deel_quotes__is_syncing %}
Matches the value of is_syncing in Salesforce.Quote for the relevant quote
{% enddocs %}

{% docs stg_salesforce_deel_quotes__is_superseding %}
True if the quote is "superseding" another quote, i.e. correcting its outcome which was previously incorrect
{% enddocs %}

{% docs stg_salesforce_deel_quotes__has_custom_tc %}
True if the quote has custom T&Cs
{% enddocs %}

{% docs stg_salesforce_deel_quotes__tcv_usd %}
Total Contract Value for the quote - grand_total on the Quote object in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_quotes__quote_start_date %}
The quote agreement's start date. In case of a committed deal, it defines the start of the Order Form commitment.
{% enddocs %}

{% docs stg_salesforce_deel_quotes__quote_end_date %}
The quote agreement's end date. In case of a committed deal, it defines the end of the Order Form commitment.
{% enddocs %}

{% docs stg_salesforce_deel_quotes__quote_approval_started_at %}
The time when the approval process for a quote started
{% enddocs %}

{% docs stg_salesforce_deel_quotes__supersede_reason_description %}
Detailed description of why a quote is being superseded
{% enddocs %}

{% docs stg_salesforce_deel_quotes__dealhub_quote_id %}
Identifier of a quote in Dealhub, a string starting with Q 
{% enddocs %}

{% docs stg_salesforce_deel_quotes__quote_name %}
Name of the quote
{% enddocs %}

