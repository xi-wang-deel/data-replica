# dim_public_files

{% docs  deel_public_files__organization_id %}
Unique identifier for the global payroll organization associated with each public file
{% enddocs %}

{% docs  deel_public_files__process_type %}
The category or nature of the procedure or action related to the public file
{% enddocs %}

{% docs  deel_public_files__sv_deleted_at %}
Timestamp for when the file was deleted from the secure vault
{% enddocs %}

{% docs  deel_public_files__sv_deleted_by_id %}
{% enddocs %}

# dim_products_of_interests

{% docs dim_products_of_interests__organization_id %}
"the organization_id which corresponds to the organization that was interested in a product"
{% enddocs %}

{% docs dim_products_of_interests__product_of_interest_id %}
"unique key for the product"
{% enddocs %}

{% docs dim_products_of_interests__is_product_activated %}
"a boolean that indiciates if the client is currently using said product that they were interested in"
{% enddocs %}

{% docs dim_products_of_interests__first_time_product_activated %}
"the first time the product was activated for the given organization"
{% enddocs %}

{% docs dim_products_of_interests__product_name %}
"the name of the product the customer was interested in at sign up"
{% enddocs %}

{% docs dim_products_of_interests__minutes_to_product_activation %}
"time to activate product, in minutes"
{% enddocs %}

{% docs dim_products_of_interests__product_of_interest_created_at %}
"the time the interest in the product was expressed"
{% enddocs %}


# dim_signup_and_onboarding_profile_steps

{% docs dim_signup_and_onboarding_profile_steps__profile_step_id %}
"unique key"
{% enddocs %}

{% docs dim_signup_and_onboarding_profile_steps__profile_id %}
"profile id of the user signing up"
{% enddocs %}

{% docs dim_signup_and_onboarding_profile_steps__current_step %}
"current step onboarding step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profile_steps__current_step_completed_datetime %}
""
{% enddocs %}

{% docs dim_signup_and_onboarding_profile_steps__previous_step %}
""
{% enddocs %}

{% docs dim_signup_and_onboarding_profile_steps__profile_type %}
"profile type of the profile"
{% enddocs %}

{% docs dim_signup_and_onboarding_profile_steps__groups_minutes_spent_on_each_step %}
"Categorizes the time spent at each step into time range groups, such as '<10m' for less than 10 minutes, '10m-20m' for 10 to 20 minutes, up to '7d<' for more than 7 days"
{% enddocs %}

{% docs dim_signup_and_onboarding_profile_steps__groups_minutes_spent_on_each_step_number %}
"Assigns a numerical value to each time range group defined in groups_minutes_spent_on_each_step, where '<10m' is 1, '10m-20m' is 2, and so on, up to '7d<' which is assigned 14"
{% enddocs %}

# dim_signup_and_onboarding_profiles

{% docs dim_signup_and_onboarding_profiles__profile_id %}
"The id associated with one of the users' profiles which can only be associated 
with a single user_id. This id is only used in the back-end of the app"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__add_bank_details %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__additional_details %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__bank_details %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__company_address_updated %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__company_created %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__compliance_docs %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__configure_your_organization %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__create_a_contract %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__create_employee_account %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__create_time_off_policy %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__days_start_to_finish %}
"time spent from first to last step in days"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__first_legal_entity_address_updated %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__first_legal_entity_created %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__first_team_created %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__onboarding_completed %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__payroll_additional_info %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__payroll_and_compliance_info %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__personal_address_updated %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__personal_details_completed %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__personal_general_updated %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__profile_completed %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__profile_type %}
"profile type of the profile"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__profile_type_chosen %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__provide_your_company_details %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__set_a_withdrawal_method %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__set_up_a_payment_method %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__sexual_harassment_training %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__sign_your_agreement %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__sign_your_contract %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__submit_additional_details %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__sync_employee_and_job_information %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__upload_compliance_documents %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__user_registered %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__user_verified %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__verify_your_identity %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__verify_your_shareholders %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__visa_assessment_information %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__visa_assessment_information_additional_questions %}
"onboarding or signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__first_invoice_paid_at %}
""timestamp at which the first invoice was paid at""
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__first_contract_effective_date %}
"Timestamp of the first contract created for this profile"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__first_contract_client_signed_at %}
"Timestamp of the signature from the client side for the first contract of the profile"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__first_contract_contractor_signed_at %}
"Timestamp of the signature from the contractor/eor side for the first contract of the profile"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__first_contract_created_at %}
"Timestamp of the creation of the first contract for the profile"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__first_contract_updated_at %}
"Timestamp of the update of the first contract for the profile"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__is_onboarding_completed %}
"Boolean that indicates if the profile completed the final onboarding step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__is_signup_activated %}
"Boolean that indicates if the profile completed the final signup step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__is_signup_completed %}
"Boolean that indicates if the profile has been activated after signing up"
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__first_contract_status %}
""
{% enddocs %}

{% docs dim_signup_and_onboarding_profiles__is_activation_completed %}
""
{% enddocs %}

# fact_admin_csat_ratings

{% docs fact_admin_csat_ratings__admin_product_review_id %}
"unique key"
{% enddocs %}

{% docs fact_admin_csat_ratings__user_id %}
"foreign key which connects to the users table"
{% enddocs %}

{% docs fact_admin_csat_ratings__action %}
"action after which review was submitted"
{% enddocs %}

{% docs fact_admin_csat_ratings__category %}
"category of the product"
{% enddocs %}

{% docs fact_admin_csat_ratings__data %}
"different json data valuable for the review"
{% enddocs %}

{% docs fact_admin_csat_ratings__message %}
"message which was submitted with the review"
{% enddocs %}

{% docs fact_admin_csat_ratings__message_category %}
"category of the product"
{% enddocs %}

{% docs fact_admin_csat_ratings__product %}
"product name"
{% enddocs %}

{% docs fact_admin_csat_ratings__rating %}
"rating of the review"
{% enddocs %}

{% docs fact_admin_csat_ratings__team_name %}
"team that owns the review"
{% enddocs %}

{% docs fact_admin_csat_ratings__product_vertical %}
"the product vertical that owns the review"
{% enddocs %}

{% docs fact_admin_csat_ratings__created_at %}
"Date when the record was created"
{% enddocs %}

{% docs fact_admin_csat_ratings__updated_at %}
"Date when the record was updated"
{% enddocs %}

# dim_feedbacks

{% docs dim_feedbacks__feedback_id %}
"unique key"
{% enddocs %}

{% docs dim_feedbacks__category_type %}
"the type of action that prompted the feedback"
{% enddocs %}

{% docs dim_feedbacks__contract_id %}
"Id of contract related to feedback"
{% enddocs %}

{% docs dim_feedbacks__profile_id %}
""
{% enddocs %}

{% docs dim_feedbacks__country %}
""
{% enddocs %}

{% docs dim_feedbacks__text %}
""
{% enddocs %}

{% docs dim_feedbacks__topic %}
"feedback topic in category"
{% enddocs %}

{% docs dim_feedbacks__user_type %}
"User type of who left the feedback"
{% enddocs %}

{% docs dim_feedbacks__created_at %}
""
{% enddocs %}

{% docs dim_feedbacks__deleted_at %}
""
{% enddocs %}

{% docs dim_feedbacks__updated_at %}
""
{% enddocs %}

{% docs dim_feedbacks___fivetran_synced %}
""
{% enddocs %}