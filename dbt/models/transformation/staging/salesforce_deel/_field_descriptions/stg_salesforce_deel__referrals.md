
# salesforce_deel__referrals

{% docs stg_salesforce_deel_referrals__referral_id %}
Identifier for a referral in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_referrals__owner_id %}
User ID of a referral's Owner; typically an AE in Deel
{% enddocs %}

{% docs stg_salesforce_deel_accounts__bdr_account_owner_id %}
BDR account owner user ID
{% enddocs %}

{% docs stg_salesforce_deel_referrals__csm_id %}
User ID of the CSM who requested a referral
{% enddocs %}
   
{% docs stg_salesforce_deel_referrals__referral_name %}
Name of the referral
{% enddocs %}
   
{% docs stg_salesforce_deel_referrals__referral_type %}
Type of referral:
- Cross-sell
- Expansion
- Renegotation
- Upsell
{% enddocs %}

{% docs stg_salesforce_deel_referrals__referral_stage %}
Stage of a referral:
- Acknowledged
- Approved
- Converted
- Submitted
- Unqualified
{% enddocs %}

{% docs stg_salesforce_deel_referrals__referral_created_at %}
Time when a referral was created
{% enddocs %} 

{% docs stg_salesforce_deel_referrals__pql_signal_list %}
For product qualified leads, a concatenated list of the signals that triggered the referral
{% enddocs %} 

{% docs stg_salesforce_deel_referrals__products_of_interest %}
Time when a referral was created
{% enddocs %}

{% docs stg_salesforce_deel_quotes__quote_id %}
Identifier for a quote, coming from Dealhub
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
Total discount for a quote, in USD
{% enddocs %}
