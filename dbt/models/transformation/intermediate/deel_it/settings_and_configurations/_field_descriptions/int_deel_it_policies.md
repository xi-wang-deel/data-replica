# int_deel_it_policies

{% docs int_deel_it_policies__user_id %}
Unique identifier for the user. This is the primary key for this model as it operates at user grain.
{% enddocs %}

{% docs int_deel_it_policies__organization_id %}
Foreign key reference to the organization that the user belongs to. Links to the organizations table.
{% enddocs %}

{% docs int_deel_it_policies__it_policy_id %}
Foreign key reference to the IT policy assigned to this user. Links to the it_policies table.
{% enddocs %}

{% docs int_deel_it_policies__hardware_policy_id %}
Foreign key reference to the hardware policy associated with the user's IT policy. Links to the hardware_policies table.
{% enddocs %}

{% docs int_deel_it_policies__product_id %}
Foreign key reference to the product associated with the user's hardware policy. Links to the products table through product_hardware_policies.
{% enddocs %}

{% docs int_deel_it_policies__deel_organization_id %}
Deel organization ID mapped from Hofy organization ID. Provides the corresponding Deel organization identifier for cross-system analysis.
{% enddocs %}

{% docs int_deel_it_policies__policy_name %}
Name of the IT policy assigned to this user. Used for identification and display purposes.
{% enddocs %}

{% docs int_deel_it_policies__policy_note %}
Additional notes or description for the IT policy assigned to this user. Provides context about the policy's purpose or specific requirements.
{% enddocs %}

{% docs int_deel_it_policies__policy_color %}
Color code associated with the IT policy for UI display purposes. Used in dashboards and interfaces to visually distinguish policies.
{% enddocs %}

{% docs int_deel_it_policies__hardware_policy_name %}
Name of the hardware policy associated with the user's IT policy. Provides context about the hardware configuration.
{% enddocs %}

{% docs int_deel_it_policies__organization_name %}
Name of the organization that the user belongs to. Provides business context for user's organizational affiliation.
{% enddocs %}

{% docs int_deel_it_policies__organization_type %}
Type classification of the organization (e.g., 'enterprise', 'startup', 'nonprofit'). Helps categorize user's organizational context.
{% enddocs %}

{% docs int_deel_it_policies__organization_status %}
Current status of the organization (e.g., 'active', 'inactive', 'suspended'). Indicates if the organization is currently operational.
{% enddocs %}

{% docs int_deel_it_policies__over_budget_action %}
Action taken when hardware purchases exceed the allocated budget for this user's policy. Common values: 'block', 'warn', 'approve'.
{% enddocs %}

{% docs int_deel_it_policies__within_budget_action %}
Action taken when hardware purchases are within the allocated budget for this user's policy. Common values: 'auto_approve', 'require_approval'.
{% enddocs %}

{% docs int_deel_it_policies__allowance_amount %}
Maximum monetary amount allowed for hardware purchases under this user's policy. Specified in the allowance_currency.
{% enddocs %}

{% docs int_deel_it_policies__allowance_products_count %}
Maximum number of products that can be purchased under this user's policy. Used to limit quantity-based purchases.
{% enddocs %}

{% docs int_deel_it_policies__is_default_policy %}
Boolean flag indicating if the user's IT policy is the default policy for their organization. Only one policy per organization should be marked as default.
{% enddocs %}

{% docs int_deel_it_policies__auto_approve_first_laptop %}
Boolean flag indicating if the first laptop purchase for this user is automatically approved without manual review.
{% enddocs %}

{% docs int_deel_it_policies__team_member_create_order_enabled %}
Boolean flag indicating if this user can create orders directly without going through an approval process.
{% enddocs %}

{% docs int_deel_it_policies__override_company_default_contract_settings %}
Boolean flag indicating if this user's policy overrides the company's default contract settings for hardware purchases.
{% enddocs %}

{% docs int_deel_it_policies__user_is_active %}
Boolean flag indicating if the user is currently active in the system.
{% enddocs %}

{% docs int_deel_it_policies__organization_created_at %}
Timestamp when the user's organization was created. Provides context about the organization's tenure.
{% enddocs %}

{% docs int_deel_it_policies__policy_created_at %}
Timestamp when the user's IT policy was created. Currently null as this field is not available in the source data.
{% enddocs %}

{% docs int_deel_it_policies__policy_updated_at %}
Timestamp when the user's IT policy was last updated. This field comes from the snowflake_record_merged_at field in the source data.
{% enddocs %}
