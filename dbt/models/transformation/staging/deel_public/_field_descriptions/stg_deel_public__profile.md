# stg_deel_public__profile

{% docs stg_deel_public__profile__profile_id %}
The id associated with one of the users' profiles which can only be associated 
with a single user_id. This id is only used in the back-end of the app
{% enddocs %}

{% docs stg_deel_public__profile__profile_uuid %}
Front-end id used in the app for user profiles, that uniquely corresponds to a profile_id 
which is used in the back-end
{% enddocs %}

{% docs stg_deel_public__profile__employee_external_id %}
reference to EMS employee id
{% enddocs %}

{% docs stg_deel_public__profile__user_id %}

{% enddocs %}

{% docs stg_deel_public__profile__team_id %}

{% enddocs %}

{% docs stg_deel_public__profile__last_team_id %}
last team user for login
{% enddocs %}

{% docs stg_deel_public__profile__last_organization_id %}

{% enddocs %}

{% docs stg_deel_public__profile__company_id %}

{% enddocs %}

{% docs stg_deel_public__profile__address_id %}

{% enddocs %}

{% docs stg_deel_public__profile__stripe_customer_id %}
for each profile we create a matching stripe user. this holds its customer id
{% enddocs %}

{% docs stg_deel_public__profile__stripe_gb_customer_id %}
for each profile we create a matching stripe user. this holds its customer id
{% enddocs %}

{% docs stg_deel_public__profile__pow_requirement_id %}

{% enddocs %}

{% docs stg_deel_public__profile__first_name %}
First name
{% enddocs %}

{% docs stg_deel_public__profile__middle_name %}
Middle name
{% enddocs %}

{% docs stg_deel_public__profile__last_name %}
Last name/ surname / family name
{% enddocs %}

{% docs stg_deel_public__profile__name_generated %}
This is a customer case statement to generate a name value from first_name, middle_name, and last_name.
{% enddocs %}

{% docs stg_deel_public__profile__name %}
Generated full name of the worker
{% enddocs %}

{% docs stg_deel_public__profile__email %}
User email address (not being used anymore)
{% enddocs %}

{% docs stg_deel_public__profile__domain %}
Domain of the profile
{% enddocs %}

{% docs stg_deel_public__profile__domain_type %}

{% enddocs %}

{% docs stg_deel_public__profile__profile_type %}
The type of profile, e.g. client, contractor, direct_employee etc.
{% enddocs %}

{% docs stg_deel_public__profile__pic_url %}
avatar url
{% enddocs %}

{% docs stg_deel_public__profile__phone_number %}
phone number
{% enddocs %}

{% docs stg_deel_public__profile__job_title %}
Job title
{% enddocs %}

{% docs stg_deel_public__profile__username %}
unique username to be used as slug for this profile
{% enddocs %}

{% docs stg_deel_public__profile__signature %}
default signature to use when signing new contracts
{% enddocs %}

{% docs stg_deel_public__profile__timezone %}
selected timezone of user, will be used for generated invoices
{% enddocs %}

{% docs stg_deel_public__profile__currency %}
default currency to use
{% enddocs %}

{% docs stg_deel_public__profile__citizen_country %}
citizen country
{% enddocs %}

{% docs stg_deel_public__profile__flags %}
misc flags
{% enddocs %}

{% docs stg_deel_public__profile__signature_url %}
image to use as signature
{% enddocs %}

{% docs stg_deel_public__profile__invitation_message %}
save custom invitation message to the user profile
{% enddocs %}

{% docs stg_deel_public__profile__advance_approval_type %}

{% enddocs %}

{% docs stg_deel_public__profile__current_onboarding_step %}
current step of a profile when onboarding
{% enddocs %}

{% docs stg_deel_public__profile__first_time_invoice_review_status %}

{% enddocs %}

{% docs stg_deel_public__profile__country %}
The user's country
{% enddocs %}

{% docs stg_deel_public__profile__kyc %}

{% enddocs %}

{% docs stg_deel_public__profile__age %}

{% enddocs %}

{% docs stg_deel_public__profile__age_bracket %}

{% enddocs %}

{% docs stg_deel_public__profile__age_bracket_year %}

{% enddocs %}

{% docs stg_deel_public__profile__residential_country %}

{% enddocs %}

{% docs stg_deel_public__profile__tax_residence_country %}

{% enddocs %}

{% docs stg_deel_public__profile__invoicing_country %}
Country of the address that appears in the user's invoices
{% enddocs %}

{% docs stg_deel_public__profile__residential_province %}

{% enddocs %}

{% docs stg_deel_public__profile__city %}
The user's city
{% enddocs %}

{% docs stg_deel_public__profile__street %}

{% enddocs %}

{% docs stg_deel_public__profile__zip %}

{% enddocs %}

{% docs stg_deel_public__profile__legal_company_name %}

{% enddocs %}

{% docs stg_deel_public__profile__company_country %}

{% enddocs %}

{% docs stg_deel_public__profile__company_province %}

{% enddocs %}

{% docs stg_deel_public__profile__company_city %}

{% enddocs %}

{% docs stg_deel_public__profile__company_zip %}

{% enddocs %}

{% docs stg_deel_public__profile__company_street %}

{% enddocs %}

{% docs stg_deel_public__profile__company_timezone %}

{% enddocs %}

{% docs stg_deel_public__profile__company_type %}

{% enddocs %}

{% docs stg_deel_public__profile__company_tax_id %}

{% enddocs %}

{% docs stg_deel_public__profile__company_personal_citizen %}

{% enddocs %}

{% docs stg_deel_public__profile__company_personal_id_type %}

{% enddocs %}

{% docs stg_deel_public__profile__company_personal_id %}

{% enddocs %}

{% docs stg_deel_public__profile__deel_fee_percent %}
how much fees will this user pay to deel. this can be modified per user
{% enddocs %}

{% docs stg_deel_public__profile__is_eor %}

{% enddocs %}

{% docs stg_deel_public__profile__is_auto_withdraw_enabled %}
when true - we will automatically send money to this user when he is getting paid by a client, so he does not need to explicitly withdraw his funds
{% enddocs %}

{% docs stg_deel_public__profile__is_auto_pay_enabled %}
DEPRECATED, when true - we will automatically pay for client contracts 5 days before due
{% enddocs %}

{% docs stg_deel_public__profile__is_own_shareholder %}

{% enddocs %}

{% docs stg_deel_public__profile__has_auto_approve_withdrawal %}
auto withdrawal approval / payout rules will run for this user''s withdrawals
{% enddocs %}

{% docs stg_deel_public__profile__is_compliance_review_confirmed %}
indicates if the profile has been reviewed by compliance team and approved/rejected
{% enddocs %}

{% docs stg_deel_public__profile__is_employee %}

{% enddocs %}

{% docs stg_deel_public__profile__has_company %}
The user has an associated company; ie the column 'company' in source data is not null
{% enddocs %}

{% docs stg_deel_public__profile__is_hris_beta_flag %}

{% enddocs %}

{% docs stg_deel_public__profile__current_onboarding_step_date %}
date of current step
{% enddocs %}

{% docs stg_deel_public__profile__birth_date %}
date of birth
{% enddocs %}

{% docs stg_deel_public__profile__pow_expiration_date %}

{% enddocs %}

{% docs stg_deel_public__profile__last_login %}
Timestamp of last login attempt of the worker. This doesn't cover the mobile logins where users select "trust this device" option as
this is not recognized as new login.
{% enddocs %}

{% docs stg_deel_public__profile__created_at %}
Timestamp when the profile record is created
{% enddocs %}

{% docs stg_deel_public__profile__updated_at %}
Timestamp when the profile record is updated
{% enddocs %}

{% docs stg_deel_public__profile__archived_at %}

{% enddocs %}

{% docs stg_deel_public__profile__dashboard %}
contains dashboard settings
{% enddocs %}

{% docs stg_deel_public__profile__company_data %}
json with company info (legal name, address etc)
{% enddocs %}

{% docs stg_deel_public__profile__data %}
extra data not requiring indexing
{% enddocs %}

{% docs stg_deel_public__profile__profile_category %}
Categorizes profile as client, worker, or other based on profile type
{% enddocs %}

{% docs stg_deel_public__profile__current_legal_entity_id %}
id of the current contractor legal entity
{% enddocs %}
