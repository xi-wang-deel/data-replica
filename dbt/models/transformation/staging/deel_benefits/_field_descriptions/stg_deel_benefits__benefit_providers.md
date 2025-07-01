# stg_deel_benefits__benefit_providers

{% docs  stg_deel_benefits__benefit_providers__ba_benefit_provider_id %}
PK of the table. Id of the benefit provider
{% enddocs %}

{% docs  stg_deel_benefits__benefit_providers__legal_entity_id %}
The legal entity that uploaded this benefit provider
{% enddocs %}

{% docs  stg_deel_benefits__benefit_providers__payroll_report_column_id %}
The employment.payroll_report_column this provider is associated with
{% enddocs %}

{% docs  stg_deel_benefits__benefit_providers__benefit_type %}
The type of benefit the provider offers
{% enddocs %}

{% docs  stg_deel_benefits__benefit_providers__country %}
Benefit Provider country
{% enddocs %}

{% docs  stg_deel_benefits__benefit_providers__billing_period_rule %}
The billing period rule for the provider, determining when an employee is first billed for benefits
{% enddocs %}

{% docs  stg_deel_benefits__benefit_providers__eligibility_rule %}
The eligibility rule for the benefit plan, determining when an employee becomes eligible for benefits
{% enddocs %}

{% docs  stg_deel_benefits__benefit_providers__eligibility_value %}
The value of the eligibility rule. For example, if the eligibility rule is NUMBER_OF_DAYS, the value is the number of days an employee must be employed to be eligible for benefits
{% enddocs %}

{% docs  stg_deel_benefits__benefit_providers__is_administered_by_deel %}
Flag indicating if provider is administered by Deel in BenAdmin.
{% enddocs %}

{% docs  stg_deel_benefits__benefit_providers__is_active %}
Flag indicating if the benefit provider is active
{% enddocs %}

{% docs  stg_deel_benefits__benefit_providers__is_visible_to_admin_only %}
Flag indicating if the benefit provider is visible only on Deel Admin
{% enddocs %}

{% docs  stg_deel_benefits__benefit_providers__deleted_at %}
When the benefit provider was deleted.
{% enddocs %}

{% docs  stg_deel_benefits__benefit_providers__currency %}
Plan cost currency configured for a provider.
{% enddocs %}

{% docs  stg_deel_benefits__benefit_providers__broker_name %}
Name of provider broker
{% enddocs %}

{% docs  stg_deel_benefits__benefit_providers__renewal_date %}
Date when provider was renewed in the country
{% enddocs %}

{% docs  stg_deel_benefits__benefit_providers__contribution_increase_percentage %}
Premium percent, displayed as "Invoice Increase %" on admin platform
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__administered_by_deel_starting_at %}
The date when the benefit started being administered by Deel.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__after_onboarding_banner_for_client %}
Stores the post onboarding banner message for clients.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__after_onboarding_banner_for_employee %}
Stores the post onboarding banner message for employees.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__allows_changes_on_coverage %}
Whether plans provided by the provider are editable by employees or not.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__are_change_events_allowed_anytime %}
Whether change events are allowed anytime or not (e.g., enroll anytime, opt out anytime).
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__is_automatic_qle_applicable %}
Whether automatic QLE is allowed for a benefit based on the country.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__is_available_on_g2n_report %}
Whether the provider is available on the G2N report.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__benefit_contribution_flat_limit %}
The benefit contribution flat limit of the benefit provider.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__benefit_id %}
Foreign key referencing the related benefit.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__billing_period_value %}
Benefit provider billing rule value.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__billing_termination_strategy %}
Billing termination strategy for the benefit.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__billing_termination_value %}
Billing termination day used for cut-off strategy.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__can_coincide_with_current_month %}
If the hire date is the first of the month, start benefits on the day of hire.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__carrier_id %}
Carrier ID of the benefit provider.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__contribution_settings %}
Shows if the client contribution is required, optional, or forbidden.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__coverage_end_date %}
End date for benefit coverage.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__coverage_start_date %}
Start date for benefits coverage.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__coverage_start_rule %}
The coverage start date rule for the provider.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__coverage_start_value %}
Benefit provider coverage start value.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__coverage_termination_strategy %}
Coverage termination strategy for the benefit.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__coverage_termination_value %}
Coverage termination day used for cut-off strategy.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__created_at %}
Timestamp when the benefit provider was created.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__is_dependents_and_waivers_required %}
Whether plans provided by the provider require dependents and waivers or not.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__enrollment_expiration_policy %}
Enrollment expiration policy for the benefit.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__franchise_amount %}
The franchise amount of the benefit provider.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__is_plan_price_fixed %}
Whether the life insurance benefit has a fixed plan price.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__is_unisure %}
Whether the benefit provider is Unisure.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__managed_by %}
Indicates who is managing the benefit provider plan.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__new_benefit_type %}
New benefit type of the benefit provider.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__note_description %}
Note description for the benefit provider.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__note_title %}
Note title for the benefit provider.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__old_id %}
Legacy ID of the benefit provider.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__onboarding_banner_for_client %}
Stores the onboarding banner message for clients.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__onboarding_banner_for_employee %}
Stores the onboarding banner message for employees.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__is_payroll_mapping_enabled %}
Controls if provider should have payroll component mapping or not.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__payroll_mapping_owner %}
The user profile who made the mapping.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__payroll_mapping_updated_at %}
Date of last update of payroll component mapping.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__policy_number %}
Policy number of the benefit provider.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__pricing_info_url %}
External URL to pricing details for a life insurance provider.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__is_processed_as_a_benefit_in_kind %}
Whether the benefit is processed as a benefit in kind (e.g., invoiced separately).
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__is_qle_applicable %}
Whether QLE is allowed for a benefit based on country.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__quote_banner %}
Stores the banner message to be shown on the quote flow.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__state %}
State of the benefit provider.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__updated_at %}
Timestamp when the benefit provider was last updated.
{% enddocs %}

{% docs stg_deel_benefits__benefit_providers__website_url %}
The benefit provider's website URL.
{% enddocs %}
