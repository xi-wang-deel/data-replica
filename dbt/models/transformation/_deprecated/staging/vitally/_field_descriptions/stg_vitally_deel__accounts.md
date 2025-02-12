
{% docs stg_vitally_deel_accounts__organization_id %}
Deel's unique ID for the account
{% enddocs %}

{% docs stg_vitally_deel_accounts__account_id %}
Vitally's unique ID for the account
{% enddocs %}

{% docs stg_vitally_deel_accounts__account_owner_id %}
Vitally ID for the User that is the account owner
{% enddocs %}

{% docs stg_vitally_deel_accounts__csm_id %}
Vitally ID for the team member that is the account's CSM
{% enddocs %}

{% docs stg_vitally_deel_accounts__sf_csm_id %}
CSM ID that is pulled from the SF_CSM_ID field in Salesforce
{% enddocs %}

{% docs stg_vitally_deel_accounts__account_executive_id %}
Vitally ID for the team member that is the account's account executive
{% enddocs %}

{% docs stg_vitally_deel_accounts__poc_profile_id %}
Main POC for an account, pulled from the vitally.custom.mainUserPoc field
{% enddocs %}

{% docs stg_vitally_deel_accounts__account_name %}
Name of the account
{% enddocs %}

{% docs stg_vitally_deel_accounts__sf_csm_name %}
CSM name pulled from the SF_CSM in Salesforce
{% enddocs %}

{% docs stg_vitally_deel_accounts__sf_csm_email %}
CSM email pulled from the SF_CSM_EMAIL in Salesforce
{% enddocs %}

{% docs stg_vitally_deel_accounts__obm_email %}
OBM email pulled from the sfdc.Onboarding_Manager_Account_Owner__r.Email field
{% enddocs %}

{% docs stg_vitally_deel_accounts__obm_manager_email %}
OBM email pulled from the sfdc.OBMManagerEmail_fx__c field
{% enddocs %}

{% docs stg_vitally_deel_accounts__status %}
Churn Status field representing if a client is churned, not churned, or not yet generating SaaS revenue.
{% enddocs %}

{% docs stg_vitally_deel_accounts__handoff_tier %}
Tier passed from field vitally.custom.handoffTier in Vitally
{% enddocs %}

{% docs stg_vitally_deel_accounts__cs_customer_tier %}
Tier value captured in the sfdc.CS_Customer_Tier__c field
{% enddocs %}

{% docs stg_vitally_deel_accounts__onboarding_status %}
Status field for onboarding pulled from the vitally.custom.onboardingComplete field in Vitally
{% enddocs %}

{% docs stg_vitally_deel_accounts__mrr %}
Monthly recurring revenue for the account
{% enddocs %}

{% docs stg_vitally_deel_accounts__nps_promoter_count %}
The number of users at the account with a last NPS score of 9 or 10
{% enddocs %}

{% docs stg_vitally_deel_accounts__nps_passive_count %}
The number of users at the account with a last NPS score of 7 or 8
{% enddocs %}

{% docs stg_vitally_deel_accounts__nps_detractor_count %}
The number of users at the account with a last NPS score <= 6
{% enddocs %}

{% docs stg_vitally_deel_accounts__user_count %}
The number of users at the account
{% enddocs %}

{% docs stg_vitally_deel_accounts__health_score %}
The account's current health score (0-10)
{% enddocs %}

{% docs stg_vitally_deel_accounts__nps_score %}
The NPS score for the account across all its users (-100 to 100)
{% enddocs %}

{% docs stg_vitally_deel_accounts__eors_first_pay_cycle %}
Number of EORs to have active and paid by first pay cycle, pulled from the vitally.custom.obmEoRsFirstPayCycle field
{% enddocs %}

{% docs stg_vitally_deel_accounts__ics_first_pay_cycle %}
Number of ICs to have active and paid by first pay cycle, pulled from the vitally.custom.obmICsFirstPayCycle field
{% enddocs %}

{% docs stg_vitally_deel_accounts__shield_first_pay_cycle %}
Number of Shielded contracts to have active and paid by first pay cycle, pulled from the vitally.custom.obmShieldFirstPayCycle field
{% enddocs %}

{% docs stg_vitally_deel_accounts__hris_first_pay_cycle %}
Number of HRIS contracts to have active and paid by first pay cycle, pulled from the vitally.custom.hrisFirstPayCycle field
{% enddocs %}

{% docs stg_vitally_deel_accounts__pts_target_active_contracts %}
Calculation to sum all first pay cycle inputs
{% enddocs %}

{% docs stg_vitally_deel_accounts__initial_mrr %}
Initial MRR value pulled from Salesforce sfdc.Initial_MRR__c field
{% enddocs %}

{% docs stg_vitally_deel_accounts__is_contacted_in_last_30d %}
TRUE if last_outbound_message_at is within the last 30 days
{% enddocs %}

{% docs stg_vitally_deel_accounts__has_responded_in_last_30d %}
TRUE if last_inbound_message_at is within the last 30 days
{% enddocs %}

{% docs stg_vitally_deel_accounts__has_csm_sent_in_last_30d %}
TRUE if last_csm_message_sent_at is within the last 30 days
{% enddocs %}

{% docs stg_vitally_deel_accounts__has_csm_received_in_last_30d %}
TRUE if last_csm_message_received_at is within the last 30 days
{% enddocs %}

{% docs stg_vitally_deel_accounts__is_onboarding_abandonment_addressable %}
Boolean field pulled from the custom vitally.custom.onboardingAbandonmentAddressable field in vitally
{% enddocs %}

{% docs stg_vitally_deel_accounts__is_onboarding_abandoned %}
Boolean field pulled from the custom vitally.custom.onboardingAbandonment field in vitally
{% enddocs %}

{% docs stg_vitally_deel_accounts__is_organization_churned_vitally %}
TRUE if organization has a churned_at value present
{% enddocs %}

{% docs stg_vitally_deel_accounts__trial_end_date %}
Datetime the account's trial is set to end
{% enddocs %}

{% docs stg_vitally_deel_accounts__next_renewal_date %}
Datetime the account is next set to renew their subscription
{% enddocs %}

{% docs stg_vitally_deel_accounts__pts_target_first_payment_date %}
Date input pulled from the vitally.custom.targetFirstPaymentDate field in Vitally
{% enddocs %}

{% docs stg_vitally_deel_accounts__onboarding_complete_date %}
Date input pulled from the vitally.custom.onboardingCompleteDate field in Vitally
{% enddocs %}

{% docs stg_vitally_deel_accounts__obm_assigned_date %}
Date that the OBM was assigned to the account (cloned from the OBM Date Assigned field)
{% enddocs %}

{% docs stg_vitally_deel_accounts__onboarding_abandonment_date %}
Date input pulled from the vitally.custom.onboardingAbandonmentDate field in Vitally
{% enddocs %}

{% docs stg_vitally_deel_accounts__churned_at %}
Datetime the account churned - based on vitally process
{% enddocs %}

{% docs stg_vitally_deel_accounts__first_seen_at %}
Datetime the account was first active in your product
{% enddocs %}

{% docs stg_vitally_deel_accounts__last_outbound_message_at %}
Datetime someone on your team last sent the account a message
{% enddocs %}

{% docs stg_vitally_deel_accounts__last_seen_at %}
Datetime the account was last active in your product
{% enddocs %}

{% docs stg_vitally_deel_accounts__onboarding_check_list_completed_at %}
Datetime for when all steps on the platform onboarding checklist are completed.
{% enddocs %}


{% docs stg_vitally_deel_accounts__last_inbound_message_at %}
Datetime a user at the account last sent your team a message
{% enddocs %}

{% docs stg_vitally_deel_accounts__last_csm_message_received_at %}
Timestamp that a CSM last received a message to the account (cloned from the CSM Last Received Message field)
{% enddocs %}

{% docs stg_vitally_deel_accounts__last_csm_message_sent_at %}
Timestamp that a CSM last sent a message to the account (cloned from the CSM Last Sent Message field)
{% enddocs %}

{% docs stg_vitally_deel_accounts__created_at %}
Datetime the account was created
{% enddocs %}

{% docs stg_vitally_deel_accounts__updated_at %}
{% enddocs %}

{% docs stg_vitally_deel_accounts__dbt_updated_at %}
Datetime the account was last updated
{% enddocs %}

{% docs stg_vitally_deel_accounts__key_roles %}
Array of objects, with each object representing a teammate assigned to a key role for the account. Each object has a vitallyUser field that references the Admin assigned to the key role and a keyRole field that details with key role the Admin is assigned to.
{% enddocs %}

{% docs stg_vitally_deel_accounts__traits %}
Set of key-value pairs to attach to the account
{% enddocs %}

{% docs stg_vitally_deel_accounts__segments %}
Array of segments (id,name)
{% enddocs %}
