# stg_deel_engine__rule_types

{% docs stg_deel_engine__rule_types__rule_type_id %}
Rule Type Identifier table PK
{% enddocs %}

{% docs stg_deel_engine__rule_types__rule_type %}
Name of the rule displayed on UI
{% enddocs %}

{% docs stg_deel_engine__rule_types__code %}
Rule code
{% enddocs %}

# stg_deel_engine__rules

{% docs stg_deel_engine__rules__rule_id %}
Identifier of the rule table PK
{% enddocs %}

{% docs stg_deel_engine__rules__last_updated_by_id %}
Profile identifier of last update
{% enddocs %}

{% docs stg_deel_engine__rules__type_id %}
Reference to rule''s type
{% enddocs %}

{% docs stg_deel_engine__rules__country_code %}
Country code of the rule
{% enddocs %}

{% docs stg_deel_engine__rules__currency %}
Rule currency
{% enddocs %}

{% docs stg_deel_engine__rules__is_latest_version %}
Is this rule instance the latest version
{% enddocs %}

{% docs stg_deel_engine__rules__is_migrated_to_engine %}
Is this rule migrated to Deel Engine from another source?
{% enddocs %}

{% docs stg_deel_engine__rules__notes %}
Outputs’ notes
{% enddocs %}

{% docs stg_deel_engine__rules__region_codes %}
Rule’s regions
{% enddocs %}

{% docs stg_deel_engine__rules__rule_name %}
Name of the rule displayed on UI
{% enddocs %}

{% docs stg_deel_engine__rules__status %}
Rule status
{% enddocs %}

{% docs stg_deel_engine__rules__user_types %}
User types rule can be applied to
{% enddocs %}

{% docs stg_deel_engine__rules__version %}
Rule version
{% enddocs %}

{% docs stg_deel_engine__rules__activated_at %}
Timestamp of when the rule got activated by the scheduled task
{% enddocs %}

{% docs stg_deel_engine__rules__archived_at %}
Timestamp of when the rule got archived by the scheduled task or on Admin UI
{% enddocs %}

{% docs stg_deel_engine__rules__created_at %}
Rule creation date
{% enddocs %}

{% docs stg_deel_engine__rules__effective_at %}
Start date of rule being in effect in UTC with offset
{% enddocs %}

{% docs stg_deel_engine__rules__updated_at %}
Rule last updated date
{% enddocs %}

# stg_deel_engine__rule_outputs

{% docs stg_deel_engine__rule_outputs__definition_id %}
Reference to the output''s definition
{% enddocs %}

{% docs stg_deel_engine__rule_outputs__formula_id %}
Reference to the formula
{% enddocs %}

{% docs stg_deel_engine__rule_outputs__parent_id %}
Reference to the parent output
{% enddocs %}

{% docs stg_deel_engine__rule_outputs__rule_id %}
Reference to the rule
{% enddocs %}

{% docs stg_deel_engine__rule_outputs__rule_output_id %}
Table PK
{% enddocs %}

{% docs stg_deel_engine__rule_outputs__rule_output_value %}
Output''s default value definied during creation flow
{% enddocs %}

{% docs stg_deel_engine__rule_outputs__unit %}
Defines output''s measurement unit
{% enddocs %}

{% docs stg_deel_engine__rule_outputs__created_at %}
Creation date of the rule output
{% enddocs %}

{% docs stg_deel_engine__rule_outputs__updated_at %}
last updated date of the rule output
{% enddocs %}

# stg_deel_engine__rule_output_definitions

{% docs stg_deel_engine__rule_output_definitions__main_field_definition_id %}
Reference to the main meaningful field for outputs with type = object
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__parent_id %}
Reference to the parent output definition
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__rule_output_definition_id %}
""
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__type_id %}
Rule''s type the output definition belongs to
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__ui_group_id %}
Defines output''s UI group, required to group controls on UI
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__hint %}
Output''s hint
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__is_currency %}
Defines if the output should be amount + currency or no
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__is_overridable %}
Defines if the output value could be overwritten by condition
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__is_required %}
Defines if the output is required or no
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__max_value %}
Defines output''s maximum value for outputs with type = number
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__min_length %}
Defines output minimum length
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__min_value %}
Defines output''s minimum value for outputs with type = number
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__possible_units %}
Defines output definition''s possible list of measurement units
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__possible_values %}
Possible values for outputs with type select, multi-select
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__prefix %}
Preffix for the output to display on UI
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__regex %}
Defines output''s regex
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__rule_output_definition_label %}
Label of output definition to display on UI
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__rule_output_definition_name %}
Reference to the parent output definition
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__sort %}
Sorting definition for outputs with type = array
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__suffix %}
Suffix for the output to display on UI, eg., %
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__text_row_count %}
Specifies the number of rows on a text field for longer values
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__ts_type %}
Custom Typescript definitions to display on FE in editor
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__ui_column %}
Defines output''s column position on UI
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__ui_order %}
Defines output''s order on UI
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__value_label %}
""
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__value_type %}
Defines output''s value type
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__visibility_condition %}
Structure of conditions to control output''s visibility depending on other output values
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__created_at %}
""
{% enddocs %}

{% docs stg_deel_engine__rule_output_definitions__updated_at %}
""
{% enddocs %}
