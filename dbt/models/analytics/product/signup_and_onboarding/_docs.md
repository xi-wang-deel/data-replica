# first_contract_type_per_country.sql

{% docs first_contract_type_per_country__organization_id %}
Unique identifier for the organization
{% enddocs %}

{% docs first_contract_type_per_country__country %}
Country where the contract is applicable or where the organization operates
{% enddocs %}

{% docs first_contract_type_per_country__first_contract_activated_at %}
The first timestamp any contract was activated for the organization
{% enddocs %}

{% docs first_contract_type_per_country__hris_first_contract_activated_at %}
The first timestamp any hris contract was activated for the organization
{% enddocs %}

{% docs first_contract_type_per_country__gp_first_contract_activated_at %}
The first timestamp any gp contract was activated for the organization
{% enddocs %}

{% docs first_contract_type_per_country__eor_first_contract_activated_at %}
The first timestamp any eor contract was activated for the organization
{% enddocs %}

{% docs first_contract_type_per_country__ic_first_contract_activated_at %}
The first timestamp any ic contract was activated for the organization (any contract that is not eor, hris or gp)
{% enddocs %}

# dim_custom_termination_reasons


{% docs custom_termination_reasons__custom_termination_reason_id %}
unique id of the custom termination reason
{% enddocs %}

{% docs custom_termination_reasons__organization_id %}
id of the organization that created the custom reason
{% enddocs %}

{% docs custom_termination_reasons__name %}
name given by the org to the termination reason
{% enddocs %}

{% docs custom_termination_reasons__description %}
description given by the org to the termination reason
{% enddocs %}

{% docs custom_termination_reasons__suggested_termination_reason %}
suggested termination reason used to create the termination reason
{% enddocs %}

{% docs custom_termination_reasons__created_at%}
Timestamp of record creation
{% enddocs %}

{% docs custom_termination_reasons__updated_at %}
Timestamp of record last update
{% enddocs %}

{% docs custom_termination_reasons__cancelled_at %}
Timestamp of record cancellation
{% enddocs %}

{% docs custom_termination_reasons__hiring_types %}
array with all the selected hiring types to which this termination will apply
{% enddocs %}

# manual_screenings_per_active_contractor

{% docs manual_screenings_per_active_contractor__month %}
The month for which the manual screenings are reported
{% enddocs %}

{% docs manual_screenings_per_active_contractor__new_contractors_and_eor %}
Count of new contractors and EORs screened in the month
{% enddocs %}

{% docs manual_screenings_per_active_contractor__total_active_contractors %}
Total number of active contractors in the month
{% enddocs %}

{% docs manual_screenings_per_active_contractor__total_screenings %}
Total number of screenings conducted in the month
{% enddocs %}

# weekly_onboarding_and_activation_metrics

{% docs weekly_onboarding_and_activation_metrics__unique_key %}
Unique key identifying each record
{% enddocs %}

{% docs weekly_onboarding_and_activation_metrics__count_activated %}
Number of profiles activated in the week
{% enddocs %}

{% docs weekly_onboarding_and_activation_metrics__count_onboarded %}
Number of profiles fully onboarded in the week
{% enddocs %}

{% docs weekly_onboarding_and_activation_metrics__count_signed_up %}
Number of profiles signed up in the week
{% enddocs %}

{% docs weekly_onboarding_and_activation_metrics__count_signup_completed %}
Number of profiles that completed signup in the week
{% enddocs %}

{% docs weekly_onboarding_and_activation_metrics__date_week %}
Date representing the week of onboarding and activation
{% enddocs %}

{% docs weekly_onboarding_and_activation_metrics__profile_type %}
Type of profile being onboarded or activated
{% enddocs %}

{% docs weekly_onboarding_and_activation_metrics__tier %}
Tier classification for the onboarding and activation metrics
{% enddocs %}

# onboarding_kyc_status

{% docs onboarding_kyc_status__signup_profile_id %}
Profile ID at the time of signup
{% enddocs %}

{% docs onboarding_kyc_status__verification_profile_id %}
Profile ID used for KYC verification
{% enddocs %}

{% docs onboarding_kyc_status__filter_30_days %}
Indicates whether the record falls within the last 30 days
{% enddocs %}

{% docs onboarding_kyc_status__final_kyc_status %}
Final status of the KYC process
{% enddocs %}

{% docs onboarding_kyc_status__final_manual_verification_status %}
Final status of the manual verification process
{% enddocs %}

{% docs onboarding_kyc_status__final_veriff_status %}
Final status of the Veriff verification process
{% enddocs %}

{% docs onboarding_kyc_status__manual_verification_status %}
Current status of the manual verification process
{% enddocs %}

{% docs onboarding_kyc_status__manual_verification_time_from_signup %}
Time taken from signup to manual verification completion
{% enddocs %}

{% docs onboarding_kyc_status__pending_verification_time_from_signup %}
Time pending from signup to start of verification
{% enddocs %}

{% docs onboarding_kyc_status__profile_type %}
Type of profile undergoing KYC
{% enddocs %}

{% docs onboarding_kyc_status__signup_completed_timestamp %}
Timestamp when the signup process was completed
{% enddocs %}

{% docs onboarding_kyc_status__veriff_screening_status %}
Status of the screening process through Veriff
{% enddocs %}

{% docs onboarding_kyc_status__veriff_verification_time_from_signup %}
Time taken from signup to Veriff verification completion
{% enddocs %}

{% docs onboarding_kyc_status__manual_verification_screening_at %}
Timestamp when the manual verification screening occurred
{% enddocs %}

{% docs onboarding_kyc_status__veriff_screening_screening_at %}
Timestamp when the Veriff screening occurred
{% enddocs %}
