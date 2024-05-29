# general 

{% docs stg_salesforce_deel__partition_date %}
For daily snapshot, at the end of the day when the snapshot was taken. Since we take the snapshot at the end of the day, 
objects created on the partition date itself will be included
{% enddocs %}

# stg_salesforce_deel__accounts

{% docs stg_salesforce_deel_accounts__account_id %}
Identifier for an account in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_accounts__organization_id %}
ID of an organization; a higher level entity above Salesforce account
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_owner_id %}
User ID of the account owner, mapping to Salesforce Users
{% enddocs %}

{% docs stg_salesforce_deel_accounts__sdr_owner_id %}
SDR owner for the account
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_onboarding_manager_id %}
User ID of the account's onboarding manager, mapping to Salesforce Users
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_alliance_manager_id %}
User ID of the account's alliance manager, mapping to Salesforce Users
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_main_poc_contact_id %}
Contact ID of the main point of contact on the customer side
{% enddocs %}

{% docs stg_salesforce_deel_accounts__csm_id %}
User ID of the CSM responsible for the account
{% enddocs %}

{% docs stg_salesforce_deel_accounts__record_type_id %}
Identifier of a record type
{% enddocs %}

{% docs stg_salesforce_deel_accounts__partner_account_id %}
Account ID for the Partnership account for a given Salesforce account
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_name %}
Name of an account in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_website %}
The company's website
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_type %}
Categorization of account, eg:
- Prospect
- Customer
- Partner
{% enddocs %}

{% docs stg_salesforce_deel_accounts__partner_channel %}
Channel associated with the partner account
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_billing_country_name %}
The name of the account's billing country
{% enddocs %}

{% docs stg_salesforce_deel_accounts__partner_type %}
The type of partner associated with the account:
- Perk
- Reseller
- Referral
- P3 Program Referral
- Revenue Share
- Affiliate
{% enddocs %}

{% docs stg_salesforce_deel_accounts__partner_priority %}
Priority of partner associated with the account, 1-3 or null
{% enddocs %}

{% docs stg_salesforce_deel_accounts__partner_ref_code %}
Reference code set up for a partner account. Meant to be unique for each account, but set up manually and some have 
been reused a lot
{% enddocs %}

{% docs base_salesforce_deel_accounts__billing_country_code %}
Country code of the account billing country
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_source %}
Lead source, the source from which we acquired this account based on contact/lead in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_company_size %}
Employee count of the company, as registered on account level in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_accounts__cs_customer_tier %}
Tier of the account set by Customer Success in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_industry %}
The industry the account's company is in
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_csm_segment %}
CS Client Segmentation of an account, based on a mix of metrics like customer size and revenue contribution

[Documentation Link](https://docs.google.com/document/d/1IZM-KdvNQ5WAGhFrg5xirB8bMD7SW3SeJZ70tKwoXXE/edit#heading=h.suzd1yj36vjt)
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_csm_journey %}
The account's csm journey which is a filter between Escalations Only / CSM Owned accounts
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_company_size_segment %}
SMB / MM / ENT; mapped from account company size (SMB - 1-200 ; MM - 201-2000 ; ENT - 2001+)
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_initial_mrr %}
The initial MRR agreed for the account when they became a customer of Deel
{% enddocs %}

{% docs stg_salesforce_deel_accounts__is_reseller %}
True if the account represents a re-seller
{% enddocs %}

{% docs stg_salesforce_deel_accounts__is_high_potential_account %}
A High Potential Account is an account that has been identified as having significant potential for growth and is therefore given special attention during onboarding and CS processes
{% enddocs %}

{% docs stg_salesforce_deel_accounts__pre_qualification_completion_score %}
% of pre-qual fields filled out
{% enddocs %}

{% docs stg_salesforce_deel_accounts__created_at %}
Time when the account was created
{% enddocs %}

{% docs stg_salesforce_deel_accounts__bda_account_status %}
The date when the BDA status was changed 
{% enddocs %}

{% docs stg_salesforce_deel_accounts__bda_account_status_date %}
BDA Status defining if the account is qualified or disqualified
{% enddocs %}

{% docs stg_salesforce_deel_accounts__owned_entities %}
List of countries where the client is active
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crunchbase_latest_round_date %}
Latest funding round date according to Crunchbase
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crunchbase_url %}
URL according to Crunchbase
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crunchbase_rank %}
Rank according to Crunchbase
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crunchbase_categories %}
Crunchbase Category
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crunchbase_acquired_by %}
Who the client was acquired by according to Crunchbase
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crunchbase_country %}
Country according to Crunchbase
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crunchbase_latest_round_funding_type_series %}
Latest funding series type according to Crunchbase
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crunchbase_number_of_acquisitions %}
Number of acquisitions according to Crunchbase
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crunchbase_all_investors %}
All investors according to Crunchbase
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crunchbase_latest_round_money_raised_in_usd %}
Money raised in last round according to Crunchbase
{% enddocs %}

{% docs stg_salesforce_deel_accounts__total_workforce %}
Number of employees in total for the company
{% enddocs %}

{% docs stg_salesforce_deel_accounts__total_workforce_region %}
Number of employees in total for the company in the given region (NAM, EMEA, LATAM, APAC)
{% enddocs %}

# stg_salesforce_deel_opportunities

{% docs stg_salesforce_deel_opportunities__opportunity_id %}
Identifier for an opportunity in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_name %}
Name of the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_owner_id %}
The owner of the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__account_id %}
The Salesforce account associated with the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_sdr_owner_id %}
The sales development rep responsible for the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_main_contact_id %}
The main contact associated with the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_main_poc_contact_id %}
The main contact marked as POC for the opportunity (most often the same as main contact)
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__sdr_owner_email %}
The email address of the SDR responsible for the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_type %}
One of:
- New Business
- Existing Business
- Expansion CSM
- Partner Referral
- Partnership Opportunity
- Alliance Opportunity
- Latam Partnership
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__onboarding_journey_types %}
Some kind of campaign related to the onboarding of an opportunity. Most common values:
- Core - Low Touch
- IC - Drip Campaign
- Global Payroll - Medium Touch
- Core - Medium Touch
- Drip Campaign
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__stage_name %}
Status of opportunity on salesforce.

| Stage Name               | description                                                    |
|--------------------------|----------------------------------------------------------------|
| Closed Lost              | Opportunity is closed. Prospect is lost.                       |
| Closed Won               | Opportunity is closed. Sales process is done. Prospect is won. |
| Evaluation               | Prospect is evaluating the product.                            |
| Interest                 | Prospect is interested in Deel product.                        |
| Proposal \ Negotiation   | Pricing proposal is sent. Working on negotiation.              |
| Onboarding               | Prospect is on onboarding stage to Deel product.               |
| Mutual Agreement         | -                                                              |
| Unqualified              | Prospect is not qualified enough to proceed sales process.     |
| First Client to Deel     | It is first client to Deel.                                    |

{% enddocs %}

{% docs stg_salesforce_deel_opportunities__stage_name_ordered %}
Same as stage_name, but with an integer before stage name to know the chronological order of the stages
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__is_won %}
True if stage_name is 'Closed Won'
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__is_no_show %}
True if there has ever been a no show status on a meeting related to the opportunity (matched to the "No Show" tickbox 
on opportunity level in Salesforce)
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__num_expected_ic %}
The number of ICs expected for the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__num_expected_eor %}
The number of EORs expected for the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__expected_mrr %}
The sum of total line item price for all product codes, i.e. the forecasted revenue for the opportunity. "amount" in 
Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__lost_reason %}
The reason the opportunity was lost
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__lost_sub_reason %}
More detailed reason of why the opportunity was lost
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__loss_detail %}
Loss detail specified in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__main_challenge %}
Main challenge faced by customer specified in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__main_value %}
Main value provided by Deel to the customer specified in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__competitor_detail %}
Notes about competitor on Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__competitor %}
Name of the competitor we lost the opportunity to
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_lead_source %}
Set as 'Marketing' if lead source category is 'Inbound-Marketing' and lead source is 'Inbound-Deel-Website', otherwise
lead_source_v_2_c
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_lead_source_category %}
The main source category for the opportunity, based on lead_source_category_v_2_c
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__partner_lead_source %}
Lead source of the partner generating the opportunity 
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__forecasting_category %}
"Potential to Close" in Salesforce, possible values (if included):
- Pipeline
- Best Case
- Commit
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__loss_stage %}
The stage the opportunity was in before it was lost
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_created_at %}
The time of when the opportunity was created
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__first_demo_date %}
The date of the first demo being held for the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__qualified_meeting_date %}
The date of the first meeting where the opportunity was qualified, typically between demo and Sales qualified 
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__sales_qualified_date %}
The date of when the opportunity was converted into a Sales Qualified Stage
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_close_date %}
The date of when the opportunity was closed (with any outcome)
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__qualifying_source_type %}
The last source that drives opportunity to be sales qualified. It is stamped by RevOps team. 
It can be Inbound, Outbound, Partner or Other.
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__qualifying_source_category %}
The last source that drives opportunity to be sales qualified. It is stamped by RevOps team. 
It is used by marketing team to identify marketing generated SQOs and marketing assisted SQOs.
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__deal_room_status %}
External status of a quote sent out to a customer:
- DRAFT
- WON
- PUBLISHED
- OF SIGNED
{% enddocs %}

{% docs stg_salesforce_deel_quotes__deal_type %}
The type of deal we have with the customer: 
- PAYGO
- Committed
- Customer Self Sign-Up
- Self-serve

The first two are covered by CPQ
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__amount %}
Total price for the whole order form
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__missing_product_features %}
Product features Deel misses, which led to loss of an opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__missing_product_features_detail %}
Free text information of what product features misses led to loss of an opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__global_payroll_account_owner_id %}
Identifier of the Global Payroll AE for the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__ai_notes_closed_lost_reason_category %}
Reason Category based on AI Notes from Gong call
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__ai_notes_closed_lost_summary %}
Closed lost summary based on AI Notes from Gong call
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__ai_notes_competitor %}
Competitor based on AI Notes from Gong call
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__ai_notes_pricing_specifics %}
Pricing specifics
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__ai_notes_prospects_pain_points %}
Prospect pain points based on AI Notes from Gong call
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__ai_notes_existing_systems %}
Customer's existing systems based on AI Notes from Gong call
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__payspace_sale_type %}
Type of sale classified by PaySpace
{% enddocs %}

# stg_salesforce_deel__users_daily

{% docs stg_salesforce_deel_users_daily__user_id %}
Identifier for a user (Deel employee) in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__name %}
The user's name
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__email %}
The user's email
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__title %}
The user's title
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__country %}
The user's country
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__region %}
The user's region (note: stamped when the user was created; regional definitions can change over time)
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__sub_region %}
The user's sub_region (note: based on current value; regional definitions can change over time)
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__deel_department %}
The user's department
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__sub_department %}
The users sub_department (note: currently utilized by CS team to distinguish between teams)
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__segment %}
The user's sales segment (note: based on current value; regional definitions can change over time)
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__team %}
The user's current team
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__sales_lead %}
The lead of the user's current sales org
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__manager %}
The user's current manager
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__role %}
The user's current role
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__seniority_level %}
The user's current seniority level
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__products %}
The products the user is currently responsible (EG EOR/IC)
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__region_tier %}
The tier of the user's current region
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__is_manager %}
True if the user currently holds a managerial position
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__user_created_at %}
The time when the user was created
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__user_last_modified_at %}
The time when the user was last modified (eg team / region changed)
{% enddocs %}

# stg_salesforce_deel__account_team_members

{% docs stg_salesforce_deel__account_team_members__account_team_member_id %}
User ID of the account team member
{% enddocs %}

{% docs stg_salesforce_deel_account_team_members__account_team_member_id %}
User ID of the account team member
{% enddocs %}

{% docs stg_salesforce_deel_account_team_members__team_member_role %}
Role of the user, on the account in question
{% enddocs %}

{% docs stg_salesforce_deel_account_team_members__account_team_member_created_at %}
Time when the team member was created in Salesforce
{% enddocs %}

# stg_salesforce_deel__opportunity_team_members

{% docs stg_salesforce_deel_opportunity_team_members__opportunity_team_member_id %}
User ID of the opportunity team member
{% enddocs %}

{% docs stg_salesforce_deel__opportunity_team_members__team_member_role %}
Role of the user, on the opportunity in question
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_team_members__opportunity_team_member_created_at %}
Time when the team member was created in Salesforce
{% enddocs %}

# stg_salesforce_deel_opportunity_line_items

{% docs stg_salesforce_deel_opportunity_line_items__opportunity_id %}
Identifier for an opportunity in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__line_item_id %}
Identifier for a line item (i.e. a product) under an opportunity in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__product_code %}
The type of product the line item is for, eg "EOR", "IC"
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__line_item_name %}
The name of the line item
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__line_item_quantity %}
The number of forecasted items needed for this opportunity. Note: this is set by sales when the opportunity is created, 
and we currently have no way of confirming how many items were actually used 
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__line_item_quantity_first_pay_cycle %}
The number of forecasted items needed for this opportunity during the first pay cycle only. Note: This is not always 
fulfilled
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__line_item_unit_price %}
The price per unit paid by the customer in question, after discounts
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__line_item_list_price %}
The list price per unit before discounts, may change for individual customers 
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__line_item_country_name %}
The country that the line item applies to
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__line_item_created_at %}
The time when the line item was created
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__line_item_last_modified_at %}
The last time the line item was modified
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__first_invoice_date %}
The date of the first invoice for each line item 
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__order_form_year %}
In Dealhub, different years of a deal are recorded as separate line items. This tells us the year that the line item is 
for (e.g. "Year 1")
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__net_price %}
The price for one unit, for one month
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__expected_mrr %}
The price for the whole line item, for one month
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__order_form_minimum_payment %}
Minimum payment for the line item
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__order_form_duration %}
The duration of the deal, in months
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__order_form_start_date %}
The first date for which the deal is active
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__order_form_end_date %}
The last date for which the deal is active
{% enddocs %}

# stg_salesforce_deel_events / stg_salesforce_deel_tasks
{% docs stg_salesforce_deel_activities__activity_id %}
Identifier for an event or a task
{% enddocs %}

{% docs stg_salesforce_deel_activities__activity_owner_id %}
User ID of the Deel user performing an activity
{% enddocs %}

{% docs stg_salesforce_deel_activities__account_id %}
The account an activity relates to
{% enddocs %}

{% docs stg_salesforce_deel_activities__who_id %}
For Salesforce events and tasks, internally "who_id" refers to the lead or contact that the activity relates to (e.g.
the external user that received a phone call or email). This matches lead_id or contact_id (can be either) in the 
respective tables
{% enddocs %}

{% docs stg_salesforce_deel_activities__activity_category %}
'Event' or 'Task'
{% enddocs %}

{% docs stg_salesforce_deel_activities__activity_sub_category %}
Confusingly called sub_type in Salesforce, but really a superset of task/event types:
- ListEmail
- Call
- Email
- Task
- Event
{% enddocs %}

{% docs stg_salesforce_deel_activities__activity_type %}
A specific type of event or task, subtype of activity_sub_category
{% enddocs %}

{% docs stg_salesforce_deel_activities__inbound_product_interest %}
Product interest that relates to the task/event
{% enddocs %}

{% docs stg_salesforce_deel_activities__response_status %}
The contact's response to an event invite:
- Declined
- NotResponded
- Accepted
- Maybe 
{% enddocs %}

{% docs stg_salesforce_deel_activities__call_duration_in_seconds %}
The duration of a call in seconds
{% enddocs %}

{% docs stg_salesforce_deel_activities__is_more_than_three_mins %}
True if call_duration_in_seconds is higher than 180
{% enddocs %}

{% docs stg_salesforce_deel_activities__activity_date %}
The date when the activity happened. Note: for Events, this is the date of the created_at timestamp, but the Task 
object has its own field (also called activity_date) which is used here, and can deviate from created_at  
{% enddocs %}

{% docs stg_salesforce_deel_activities__created_at %}
The time when the activity was created
{% enddocs %}

{% docs stg_salesforce_deel_activities__completed_at %}
The time when the activity ended
{% enddocs %}

{% docs stg_salesforce_deel_activities__last_modified_at %}
The time when the activity was last modified on Salesforce
{% enddocs %}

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

# stg_salesforce_deel__users

{% docs stg_salesforce_deel_users__user_id %}
Identifier of an internal user on Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_users__manager_id %}
ID of the user's manager
{% enddocs %}

{% docs stg_salesforce_deel_users__name %}
Name of the user
{% enddocs %}

{% docs stg_salesforce_deel_users__email %}
The user's Deel email address
{% enddocs %}

{% docs stg_salesforce_deel_users__title %}
The user's title
{% enddocs %}

{% docs stg_salesforce_deel_users__country %}
Country where the user is based
{% enddocs %}

{% docs stg_salesforce_deel_users__region %}
The sales region the user is supporting
{% enddocs %}

{% docs stg_salesforce_deel_users__sub_region %}
Sales subregion the user is supporting
{% enddocs %}

{% docs stg_salesforce_deel_users__region_tier %}
Tier of the user's region
{% enddocs %}

{% docs stg_salesforce_deel_users__deel_department %}
Internal department of the user
{% enddocs %}

{% docs stg_salesforce_deel_users__sub_department %}
The user's sub-department
{% enddocs %}

{% docs stg_salesforce_deel_users__segment %}
Segment the user is supporting
{% enddocs %}

{% docs stg_salesforce_deel_users__sales_lead %}
Sales lead of the user's team
{% enddocs %}

{% docs stg_salesforce_deel_users__manager %}
Deprecated field for manager, mixes IDs and names. TODO: Clean up Looker content depending on this field and delete
{% enddocs %}

{% docs stg_salesforce_deel_users__seniority_level %}
The user's seniority level
{% enddocs %}

{% docs stg_salesforce_deel_users__role %}
The user's role in Deel
{% enddocs %}

{% docs stg_salesforce_deel_users__products %}
List of Products the user is supporting 
{% enddocs %}

{% docs stg_salesforce_deel_users__department %}
Internal department of the user
{% enddocs %}

{% docs stg_salesforce_deel_users__user_timezone %}
Internal department of the user, e.g. "America/Los_Angeles" 
{% enddocs %}

{% docs stg_salesforce_deel_users__hours_to_utc %}
Time diff in hours from a user's time zone and UTC (e.g. -7 for "America/Los_Angeles" )
{% enddocs %}

{% docs stg_salesforce_deel_users__user_created_at %}
Time when the user was created
{% enddocs %}

{% docs stg_salesforce_deel_users__is_manager %}
True if the user is currently a people manager
{% enddocs %}

{% docs stg_salesforce_deel_users__is_currently_active %}
True if the user is currently employed at Deel (for analysis of old cohorts we include past employees as well in our datasets)
{% enddocs %}

{% docs stg_salesforce_deel_users__user_last_modified_at %}
Time when the user was last modified in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_users__team %}
Team the user is in
{% enddocs %}
