{% docs stg_hofy_s3__hofy_organization_id %}
Hofy's internal platform identifier for a customer organization. These are incrementing integers. We have an organization entry for every organization that has ever had an account, including those who do trials and then churn. One organization can have multiple subsidiaries which we refer to in our data model as billing entities. 
{% enddocs %}

{% docs stg_hofy_s3__deel_organization_uuid %}
Deel Organization UUID pulled from the Deel IT platform. Syncing between Deel IT and Deel core platforms is managed by the Deel IT backend.
{% enddocs %}

{% docs stg_hofy_s3__hofy_salesforce_account_id %}
The salesforce account ID for this organization. When a deal is closed with a new customer the accounts team will create their account in the Hofy platform, then copy paste the Hofy organization id back into salesforce. Not all salesforce accounts get an entry in this table as organizations that do not convert never get a hofy platform organization id.
{% enddocs %}

{% docs stg_hofy_s3__organization_name %}
Display name of the overarching customer organization.
{% enddocs %}

{% docs stg_hofy_s3__cognism_id %}
Hofy use a third party SaaS plugin for salesforce called Cognism that enriches our customer organization data with useful metadata (headcount, industry and more). They do an entity matching on the organization and provide a unique identifier for each corporate entity. We include is here as a know good third party matching key.
Blah blah
{% enddocs %}

{% docs stg_hofy_s3__company_headcount_salesforce %}
The total employee headcount for this customer organization, populated by Cognism in the first instance but patched by our account execs under their discretion. We use this to categorise our customers in `company_size_segment`, and include here so we can remap to Deel customer size segments.
{% enddocs %}

{% docs stg_hofy_s3__company_size_segment %}
Hofys internal banding for customer size segments, included here so we can reconcile reports back to Hofys existing BI reports.
{% enddocs %}

{% docs stg_hofy_s3__contract_signed_date %}
The date the customer organization signed the contract. Not the same as the first  date they incurred revenue. In Hofy data model this means the same as the day the deal was Won. Useful for cohort bucketing.
{% enddocs %}

{% docs stg_hofy_s3__default_subsidiary_country_code %}
Geographical region for where the customer is located. We take the two digit ISO country code for where the "main subsidiary" of the organization is located, as entered into salesforce by the account execs.
{% enddocs %}

{% docs stg_hofy_s3__default_subsidiary_registered_company_number %}
A catch all field to store the local region government identifer for each organization. In the UK this would be the Companys House registration number for example, but we store IDs from different registration regimes all in the same field.
{% enddocs %}

{% docs stg_hofy_s3__domain %}
The web domain for the customer organization with the pre-pending `www.` removed. We capture this in salesforce at account creation and where missing patch it with the email domain of the customer's users (managment level).
{% enddocs %}
