# stg_salesforce_deel__opportunities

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

{% docs stg_salesforce_deel_opportunities__opportunity_hr_solutions_consultant_id %}
User ID of the Deel HR owner ID for the opportunity; Deel_HR_Account_Owner_c in Salesforce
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

{% docs stg_salesforce_deel_opportunities__has_auto_renewal %}
True if the order form automatically renews after the end date.
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__has_opted_out_of_auto_renewal %}
True if the client has opted out of auto renewing this renewal opportunity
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
Lead source of main poc of opportunity. Used for identifying inbound vs outbound leads, with some detail
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_lead_source_category %}
Lead source category of main poc of opportunity. Higher level lead source info, e.g. Inbound-Marketing
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_lead_source_assets %}
Lead source asset of main poc of opportunity. Third level details of lead source
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_lead_source_details %}
Lead source detail of main poc of opportunity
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

{% docs stg_salesforce_deel_opportunities__opportunity_created_date %}
The date of when the opportunity was created
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__first_demo_date %}
The date of the first demo being held for the opportunity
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

{% docs stg_salesforce_deel_opportunities__qualifying_horseman %}
Identifies the team qualifying the opportunity, such as Marketing or SDR.
Used to measure the effectiveness of each team.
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

{% docs stg_salesforce_deel_opportunities__superseding_quote %}
Defines is the order form is superseding the original one for the Account
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__order_form_signed_date %}
Order Form signature date. Defined when DealRoom Status moves to `won`.
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__order_form_start_date %}
Start Date on the order form contract
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__order_form_end_date %}
End Date on the order form contract
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__global_payroll_solution_engineer_user_id %}
User ID of the GP Solution Engineer for the opportunity; global_payroll_solution_engineer_user_c in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__peo_solutions_consultant_id %}
User ID of the PEO Solution Consultant for the opportunity; peo_solutions_consultant_c in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__related_associated_opportunity_id %}
Opportunity ID of the original opportunity depending on the situation.
For a renewal opportunity, this would be the main opportunity that is being renewed.
For a superseding opportunity, this would be the opportunity that is being superseded.
For a co-term opportunity, this would be the opportunity that is being co-termed.
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__renewal_opportunity_id %}
Opportunity ID of the Renewal Opportunity for this Opp
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__discovery_sheet %}
Link to the Pre-Sale: Global Payroll Discovery Sheet
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__metrics %}
MEDDICC -  Quantifiable indicators that assess the value proposition of a solution. Metrics can be financial, time efficiency-related, or people-oriented
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__economic_buyer %}
MEDDICC -  Salesforce Contact ID for the individual with decision-making authority and budget control. This role is crucial for aligning sales efforts with the decision - maker’s needs and expectations.
{% enddocs %} 

{% docs stg_salesforce_deel_opportunities__decision_process %}
MEDDICC - Understanding how an organization makes and executes decisions, including the people involved, the timing, and the purpose. This also includes the paperwork process.
{% enddocs %} 

{% docs stg_salesforce_deel_opportunities__decision_criteria %}
MEDDICC -  Involves evaluating vendors based on technical and business criteria. These criteria are usually linked to the pain points experienced by the client and the objectives they wish to achieve.
{% enddocs %} 

{% docs stg_salesforce_deel_opportunities__identify_pain %}
MEDDICC - Three-step process involving identifying, indicating (quantifying), and implicating the pain. It focuses on understanding the client’s challenges and the impact of these challenges on their business. 
{% enddocs %} 

{% docs stg_salesforce_deel_opportunities__competitor_list_closed_won %}
Name of the competitor we won the opportunity
{% enddocs %} 

{% docs stg_salesforce_deel_opportunities__champion %}
MEDDICC - Salesforce Contact ID identifying a stakeholder within the client’s organization who owns the pain and has influence, effectively advocating the solution internally.
{% enddocs %} 

{% docs stg_salesforce_deel_opportunities__champion_details %}
MEDDICC - Details about the opportunitiy champion
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__medicc_last_updated %}
Stamps the date of when any MEDDICC field is updated
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__next_step %}
Details about the next step required in the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__next_step_date %}
Date of the next step
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__pre_qualification_date %}
The date when the opportunity was converted to Pre-Qualification Stage
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__evaluation_date %}
The date when the opportunity was converted to Evaluation Stage
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__proposal_negotiation_date %}
The date when the opportunity was converted to Proposal Negotiation Stage
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__mutual_agreement_date %}
The date when the opportunity was converted to Mutual Agreement Stage
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__onboarding_date %}
The date when the opportunity was converted to Onboarding Stage
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__is_from_legal_pad_migration %}
True if the opportunity in Salesforce came from the Legal Pad migration on Oct 5th 2024.
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__is_renewal %}
Opportunity Type is Sales Led Renewal or Auto-Renewal
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__is_sales_led_renewal %}
Opportunity Type is Sales Led Renewal
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__is_credit_rollover_enabled %}
True if the order form includes the year-over-year credit rollover term, which allows unused credits to be rolled over into next year.
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__billing_term %}
Defines how the billing is set up: Annual upfront, Monthly upfront, Quarterly upfront, Semi-Annual upfront or Monthly in Arrears
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__is_upfront_billing_term %}
If the billing term is any of the upfront options (Annual upfront, Monthly upfront, Quarterly upfront, Semi-Annual upfront)
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__closed_won_reason %}
The reason why the opportunity could won
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__closed_won_details %}
The other reason why we could won the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__loyalty_credits %}
Discounted amount in USD for loyalty credits, tracked on the Opportunity object in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__partner_credits %}
Discounted amount in USD for partner credits, tracked on the Opportunity object in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__credit_rollover_percent_allowed %}
Specifies the percentage of the yearly order form cost than can be rolled over into the next year.
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__auto_renewal_opt_out_days %}
Number of days of notice that the client must give to opt out of auto-renewing this contract. 
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__late_renewal_dd_exception_days %}
Number of days that Deal Desk is allowing an opportunity to be renewed after its deadline.
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__order_form_duration_months %}
Number of months between order form start date and end date.
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__method_of_booking %}
The field allows tracking which method was used to book the demo that generated the opportunity, in order to be able to check and measure success across each channel, enabling sequence optimizations.
Mandatory since October 2024.
Possible values are Phone Call, Email, Inbound, Linkedin, Whatsapp, Event, Discord, Telegram
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__benefit_referrals %}
These fields are used for analysis of benefit referrals, which are tracked in the Opportunity object on Salesforce despite 
not being actual opportunities (i.e. they don't have products, no sales cycle etc), just revenue we get from referring customers 
to other companies
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__partnership_sub_type %}
Sub-type of the partnership associated with opportunity.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__opportunity_mobility_solutions_consultant_id %}
User ID of the opportunity's Mobility Solutions Consultant on Salesforce (might be different from the account consultant)
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_created_by_id %}
The creator of the opportunity.
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_go_live_date %}
Estimated time the client will go live with the opportunity's products
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__previous_auto_renewal_opt_out_date %}
For a renewal opportunity, this is auto renewal opt out date of the original opportunity.
This represents the latest date the client that the client can give Deel notice for not renewing their existing order form.
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opted_out_of_auto_renewal_date %}
The date that the client gave notice to Deel for not auto-renewing their order form.
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__winn_ai_champion %}
Field enriched by WINN AI with the champion based on a call linked to the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__winn_ai_economic_buyer %}
Field enriched by WINN AI with the economic buyer based on a call linked to the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_record_type_id %}
Id of the record type for the opportunity, used to identify specific types of opportunities like Benefit Referrals
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__benefit_referrals_benefit_category_type %}
The category of the benefit referral, used to identify the type of benefit being referred.
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__qualifying_source_category_gtm %}
Stamped by Snowflake, identifies the primary source category qualifying the opportunity, such as Marketing Influenced or Partner Influenced.
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__horseman_gtm %}
Stamped by Snowflake, identifies the team responsible for qualifying the opportunity, such as Marketing or SDR
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__aws_billing_id %}
ID that can be linked to the Billing in AWS Marketplace.
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__aws_offer_id %}
ID that can be linked to the Offer in AWS Marketplace.
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__aws_offer_status %}
Status of the Offer in AWS Marketplace. Can Active or null
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__is_aws_marketplace %}
Boolean to track if an opportunity is in AWS Marketplace
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__is_rfp_required %}
Boolean to track if an opportunity requires RFP.
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__solution_consultant_referral_source_category %}
SSOT for solution consultant team the source of the referral.
Logic: https://docs.google.com/document/d/1PeF45NvIv4wuOOXuNXFd6dEXtXuKUnOc141UIOx0sRQ/edit?tab=t.0
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__original_order_form_opportunity_ids %}
Original order form opportunity IDs
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__num_days_since_last_stage_change %}
Number of days since the last stage change
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__gp_forecast %}
GP's version of Forecast Category
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__gp_ae_comments %}
GP AE's Comments/Next Steps
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__deel_hr_forecast %}
Deel HR version Forecast Category
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__hr_ae_next_steps %}
HR AE's Comments/Next Steps
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__aligned_page %}
Link to Aligned page
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__r_r_gp_to_obm_deck %}
Link to GP to OBM Roles & Responsibilities Deck
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__map_cp %}
Link to MAP/CP
{% enddocs %}