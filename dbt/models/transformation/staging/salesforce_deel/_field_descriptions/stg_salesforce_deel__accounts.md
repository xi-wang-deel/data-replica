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

{% docs stg_salesforce_deel_accounts__account_country_iso_code %}
The ISO alpha-2 country code of the account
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
Priority of partner associated with the account, 1-3 or null. Based on partner_account_id
{% enddocs %}

{% docs stg_salesforce_deel_accounts__partner_sub_channel %}
Sub-Channel of the partner account, based on partner_account_id
{% enddocs %}

{% docs stg_salesforce_deel_accounts__partner_commercial_model %}
The agreed uppon commercial model for the partnership relation
{% enddocs %}

{% docs stg_salesforce_deel_accounts__partner_lead_source %}
Lead source of partner, based on partner_account_id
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

{% docs stg_salesforce_deel_accounts__is_opted_out_of_reference_participation %}
Flag to identify whether the account opted out of reference participation. True means the account has opted out and it should be excluded from any reference-related usage.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__pre_qualification_completion_score %}
% of pre-qual fields filled out
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_created_at %}
Time when the account was created
{% enddocs %}

{% docs stg_salesforce_deel_accounts__bda_account_status %}
BDA Status defining if the account is qualified or disqualified
{% enddocs %}

{% docs stg_salesforce_deel_accounts__bda_account_status_date %}
The date when the BDA status was changed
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

{% docs stg_salesforce_deel_accounts__partner_offer_amount %}
The percentage of revenue share offered to the partner for Revenue Share cases or the total offer value for non revenue-share cases.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__total_workforce %}
Number of employees in total for the company
{% enddocs %}

{% docs stg_salesforce_deel_accounts__total_workforce_region %}
Number of employees in total for the company in the given region (NAM, EMEA, LATAM, APAC)
{% enddocs %}

{% docs stg_salesforce_deel_accounts__peo_obm_id %}
PEO onboarding manager id
{% enddocs %}

{% docs stg_salesforce_deel_accounts__demandbase_journey_stage_status %}
Demandbase journey stage status
{% enddocs %}

{% docs stg_salesforce_deel_accounts__demandbase_pipeline_prediction_score %}
Demandvase prediction score
{% enddocs %}

{% docs stg_salesforce_deel_accounts__demandbase_qualification_score %}
Demandbase qualification score
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_domain %}
Domain associated with the account, e.g. Product, Services
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crediting_window_exception_days %}
The number of crediting window exception days added to the account in Salesforce. This is handled by revops. These are days that aer added to extend the crediting window
{% enddocs %}

{% docs stg_salesforce_deel_accounts__parent_account_id %}
Salesforce Account ID for the Parent Account in the company hierarchy
{% enddocs %}

{% docs stg_salesforce_deel_accounts__hofy_organization_id %}
The unique organization ID (UUID format) for the Deel IT platform. This field is the Foreign Key links to the Deel IT (legacy Hofy) platform and allows us to map won opportunities to revenue generate.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__potential_ics %}
Number of potential ICs to be sold for each Account. Mandatory field in the Account to move opportunities to the next Stage.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__potential_ics_discovery_notes %}
Additional details about the Potential ICs for each Account.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__deel_it_sdr_account_owner_id %}
User ID of the Deel IT (HOFY) SDR Account Owner, mapping to Salesforce Users.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__deel_it_solutions_consultant_id %}
User ID of the Deel IT (HOFY) Solutions Consultant, mapping to Salesforce Users.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__mobility_sdr_account_owner_id %}
User ID of the Mobility SDR Owner listed in Salesforce.Account
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crediting_window_start_date %}
Start of the account's crediting window, used for sales compensation
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crediting_window_end_date %}
End of the account's crediting window, used for sales compensation
{% enddocs %}

{% docs stg_salesforce_deel_accounts__adjusted_crediting_window_end_date %}
Adjusted end of the account's crediting window, used for sales compensation
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crediting_window_start_date_gp %}
Start of the account's crediting window considering only GP, used for sales compensation
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crediting_window_end_date_gp %}
End of the account's crediting window considering only GP, used for sales compensation
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crediting_window_start_date_deel_hr %}
Start of the account's crediting window considering only Deel HR, used for sales compensation
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crediting_window_end_date_deel_hr %}
End of the account's crediting window considering only Deel HR, used for sales compensation
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_mobility_solutions_consultant_id %}
User ID of the account's Mobility Solutions Consultant on Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_accounts__zoominfo_id %}
Unique Zoominfo ID for the account.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crunchbase_id %}
Unique Crunchbase ID for the account.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__cognism_id %}
Unique Cognism ID for the account.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__duns_and_bradstreet_id %}
Unique Duns & Bradstreet ID for the account.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__duns_and_bradstreet_website %}
Website URL associated with the account in Duns & Bradstreet .
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crunchbase_website %}
Website URL associated with the account in Crunchbase.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__cognism_website %}
Website URL associated with the account in Cognism.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__revops_website %}
Account website in Salesforce populated by RevOps
{% enddocs %}

{% docs stg_salesforce_deel_accounts__zoominfo_country %}
Country associated with the ZoomInfo account.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__duns_and_bradstreet_country %}
Country of the account as recorded by Dun & Bradstreet.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__cognism_country %}
Country of the account in Cognism.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__revops_country %}
Country of the account as determined by RevOps.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__sfdc_employees %}
Number of employees listed in Salesforce.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__sfdc_2_employees %}
Alternative employee count field from Salesforce.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__zoominfo_employees %}
Employee count as recorded by ZoomInfo.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__duns_and_bradstreet_employees %}
Number of employees according to Dun & Bradstreet.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crunchbase_employees %}
Employee count sourced from Crunchbase.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__revops_employees %}
Employee count recorded by RevOps.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__vendor_employees %}
Employee count from a third-party data vendor (based on salesforce automation)
{% enddocs %}

{% docs stg_salesforce_deel_accounts__sfdc_sic %}
Standard Industry Classification (SIC) code from Salesforce.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__vendor_industry %}
Industry category as classified by the data vendor.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__duns_and_bradstreet_industry %}
Industry classification according to Dun & Bradstreet.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__crunchbase_industry %}
Industry classification from Crunchbase.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__cognism_industry %}
Industry sector listed in Cognism.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__revops_industry %}
Industry classification as recorded by RevOps.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__segment_rev_ops %}
Account segment as recorded by RevOps.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__linkedin_company_size %}
Company size as recorded on LinkedIn
{% enddocs %}

{% docs stg_salesforce_deel_accounts__linkedin_url %}
URL of the account's LinkedIn page
{% enddocs %}

{% docs stg_salesforce_deel_accounts__partner_tier %}
Tier of the Partner Account. Can be Platinum, Gold, Silver or Bronze
{% enddocs %}

{% docs stg_salesforce_deel_accounts__main_poc_territory %}
Territory of the account’s main point of contact.
Useful for slicing accounts by who is responsible for them at the regional or territory level.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__revops_account_territory %}
Territory of the account’s defined by RevOps
{% enddocs %}

{% docs stg_salesforce_deel_accounts__ae_territory_designation %}
Territory assigned to the account’s Account Executive.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__has_active_reference %}
Boolean showing true if the organization is an active participant of Deel advocate program which is used to recruit customers to become formal advocates who are willing to be sales references for Deel.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__deel_it_csm_id %}
ID of the deel IT CSM linked to this organization.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__is_opted_out_of_client_testimonial %}
True if the client has opted out of testimonials
{% enddocs %}

{% docs stg_salesforce_deel_accounts__expected_csm_client_segment %}
Field set from Salesforce, values are the following: SMB L1, MM L3, SMB L2, MM L1, SMB - Pooled Scale, SMB L3, MM L2 or ENT L3.
{% enddocs %}

{% docs stg_salesforce_deel_accounts__active_reference_date %}
Date when the account became part of the deel advocate program
{% enddocs %}

{% docs stg_salesforce_deel_accounts__inactive_reference_date %}
Date when the account is not anymore part of the deel advocate program
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_tags %}
List of tags manually added in salesforce
{% enddocs %}

{% docs stg_salesforce_deel_accounts__accelerator %}
Accelerator_c in Salesforce.Account
{% enddocs %}

{% docs stg_salesforce_deel_accounts__hris_solutions_consultant_id %}
Salesforce Id of the HRIS Solutions consultant
{% enddocs %}

{% docs stg_salesforce_deel_accounts__am_ae_handoff_date %}
Date when the account was handed over to an AE, "Handoff Date" in Salesforce
{% enddocs %}
