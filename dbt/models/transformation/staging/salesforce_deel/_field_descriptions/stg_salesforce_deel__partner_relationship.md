# stg_salesforce_deel__partner_relationship

{% docs stg_salesforce_deel_partner_relationship__partner_relationship_id %}
Identifier for a partner relationship in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__owner_id %}
Owner ID for this partner relationship
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__last_modified_by_id %}
User ID responsible for the last time the partner relationship information was modified in any way
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__account_id %}
Account ID linked to this partner relationship
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__opportunity_id %}
Opportunity ID linked to this partner relationship
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__original_partner_account_owner_manager_id %}
Partnership manager defined by the ownership of the partner account
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__original_partner_account_owner_id %}
Original partnership manager defined for this partner relationship. Used for SQO crediting
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__credited_partner_account_owner_id %}
Credited partnership manager defined for this partner relationship. Used for ARR crediting
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__partner_account_id %}
Account ID for the Partnership account for a given Salesforce account
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__partner_channel %}
Channel associated with the partner account
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__partner_lead_source %}
Lead source of the partner generating the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__partner_priority %}
Priority of partner associated with the account, 1-3 or null
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__qualifying_source_category %}
The last source that drives opportunity to be sales qualified. It is stamped by RevOps team. 
It can be Inbound, Outbound, Partner or Other.
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__partner_type %}
The type of partner associated with the account:
- Perk
- Reseller
- Referral
- P3 Program Referral
- Revenue Share
- Affiliate
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__type %} 
Definition between new business or expansion
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__partner_sub_channel %}
Sub channel associated with the partner account
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__created_date %}
Timestamp for when this partner relantionship was created
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__created_by_id %}
User ID responsible to create this partner relationship
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__last_modified_date %}
The last time the partner relationship information was modified in any way
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__is_partner_qualifying_source %}
Boolean field, will be true when it's a qualifying source
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__partner_attribution_value %}
Field used to measure the attribution revenue for a partner manager. It's used for managing partner crediting.
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__partner_manager_attribution_value %}
Percent attribution, used for partner crediting. Ranges from 0 to 1.
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__partner_relationship_name %}
Name in Salesforce of the PRO
{% enddocs %}

{% docs stg_salesforce_deel_partner_relationship__pro_created_date %}
Created date of the PRO object in Salesforce
{% enddocs %}
