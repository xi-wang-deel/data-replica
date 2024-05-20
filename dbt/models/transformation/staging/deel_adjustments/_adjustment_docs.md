# stg_deel_adjustments__adjustments

{% docs stg_deel_adjustments__adjustments__adjuster_profile_id %}
reference to adjuster profile.
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__adjustment_category_id %}
reference to adjustment category
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__contract_oid %}
""
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__id %}
Sequential primary key for the table.
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__integration_id %}
Reference to adjustment integration
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__legacy_adjustment_id %}
""
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__recurring_adjustment_id %}
""
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__adjuster_type %}
""
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__amount %}
Adjustment amount
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__contract_type %}
Adjustment contract_type
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__cycle_reference %}
""
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__date_of_adjustment %}
"Date provided by user for when the adjustment happened"
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__description %}
Description of adjustment
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__integration_name %}
""
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__original_currency %}
""
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__status %}
Status
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__title %}
""
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__vendor_name %}
""
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__created_at %}
Timestamp of when the record was created.
{% enddocs %}

{% docs stg_deel_adjustments__adjustments__updated_at %}
Timestamp of when the record was updated.
{% enddocs %}

# stg_deel_adjustments__categories

{% docs stg_deel_adjustments__categories__adjustment_category_group_id %}
Reference to adjustment category group.
{% enddocs %}

{% docs stg_deel_adjustments__categories__deel_adjustment_category_id %}
Reference to deel adjustment category when creating custom categories.
{% enddocs %}

{% docs stg_deel_adjustments__categories__id %}
Sequential primary key for the table.
{% enddocs %}

{% docs stg_deel_adjustments__categories__legacy_category_id %}
External key to eor_experience.adjustment_categories
{% enddocs %}

{% docs stg_deel_adjustments__categories__organization_id %}
Organization that owns the category. External reference for organization table.
{% enddocs %}

{% docs stg_deel_adjustments__categories__active %}
Enable/disable the category.
{% enddocs %}

{% docs stg_deel_adjustments__categories__label %}
Name of the category.
{% enddocs %}

# stg_deel_adjustments__category_contract_types

{% docs stg_deel_adjustments__category_contract_types__adjustment_category_id %}
Reference to adjustment type.
{% enddocs %}

{% docs stg_deel_adjustments__category_contract_types__id %}
Sequential primary key for the table.
{% enddocs %}

{% docs stg_deel_adjustments__category_contract_types__attachment_required %}
Indicates if attachment is required for category and contract type. This configuration can be overwritten by organization specific configuration
{% enddocs %}

{% docs stg_deel_adjustments__category_contract_types__contract_type %}
Type of contract that can use the category.
{% enddocs %}

# stg_deel_adjustments__category_groups

{% docs stg_deel_adjustments__category_groups__id %}
Sequential primary key for the table.
{% enddocs %}

{% docs stg_deel_adjustments__category_groups__label %}
Name of the category group.
{% enddocs %}

# stg_deel_adjustments__histories

{% docs stg_deel_adjustments__histories__adjustment_category_id %}
The updated adjustment category id
{% enddocs %}

{% docs stg_deel_adjustments__histories__adjustment_id %}
FK to adjustments
{% enddocs %}

{% docs stg_deel_adjustments__histories__editor_profile_id %}
Id of user profile that updated the adjustment. External reference to public.profile.id
{% enddocs %}

{% docs stg_deel_adjustments__histories__id %}
Sequential primary key for the table.
{% enddocs %}

{% docs stg_deel_adjustments__histories__amount %}
The updated adjustment amount
{% enddocs %}

{% docs stg_deel_adjustments__histories__date_of_adjustment %}
The updated date of adjustment
{% enddocs %}

{% docs stg_deel_adjustments__histories__description %}
The updated adjustment description
{% enddocs %}

{% docs stg_deel_adjustments__histories__original_currency %}
The updated adjustment original currency
{% enddocs %}

{% docs stg_deel_adjustments__histories__original_currency_amount %}
The updated adjustment original currency amount
{% enddocs %}

{% docs stg_deel_adjustments__histories__status %}
Indicates what status the adjustment was updated to.
{% enddocs %}

{% docs stg_deel_adjustments__histories__title %}
The updated adjustment title
{% enddocs %}

{% docs stg_deel_adjustments__histories__vendor_name %}
The updated adjustment vendor name
{% enddocs %}

{% docs stg_deel_adjustments__histories__created_at %}
Timestamp of when the record was created.
{% enddocs %}

# stg_deel_adjustments__payroll_event_adjustments

{% docs stg_deel_adjustments__payroll_event_adjustments__adjustment_id %}
FK to adjustments.
{% enddocs %}

{% docs stg_deel_adjustments__payroll_event_adjustments__id %}
Sequential primary key for the table.
{% enddocs %}

{% docs stg_deel_adjustments__payroll_event_adjustments__payroll_event_id %}
Reference to employment.payroll_events.
{% enddocs %}

{% docs stg_deel_adjustments__payroll_event_adjustments__created_at %}
Timestamp of when the record was created.
{% enddocs %}

# stg_deel_adjustments__reviews

{% docs stg_deel_adjustments__reviews__adjustment_id %}
FK to adjustments.
{% enddocs %}

{% docs stg_deel_adjustments__reviews__id %}
Sequential primary key for the table.
{% enddocs %}

{% docs stg_deel_adjustments__reviews__reviewer_profile_id %}
Id of user profile that created this review. External reference to public.profile.id.
{% enddocs %}

{% docs stg_deel_adjustments__reviews__reason %}
Reason of review, used when declining.
{% enddocs %}

{% docs stg_deel_adjustments__reviews__status %}
Indicates if this review is an approval or declining.
{% enddocs %}

{% docs stg_deel_adjustments__reviews__created_at %}
Timestamp of when the record was created.
{% enddocs %}

{% docs stg_deel_adjustments__reviews__deleted_at %}
Timestamp of when the record was soft deleted.
{% enddocs %}

# stg_deel_adjustments__vendors

{% docs stg_deel_adjustments__vendors__id %}
id
{% enddocs %}

{% docs stg_deel_adjustments__vendors__name %}
vendor name
{% enddocs %}
