# stg_deel_payroll_g2n__comparison_rule

{% docs stg_deel_payroll_g2n__comparison_rule__comparison_rule_id %}
Primary key of the comparison rule. Represents a single field-matching rule during the comparison
{% enddocs %}

{% docs stg_deel_payroll_g2n__comparison_rule__comparison_id %}
Unique identifier that links this rule to a specific comparison. Used to group rules under a single comparison execution
{% enddocs %}

{% docs stg_deel_payroll_g2n__comparison_rule__is_matcher %}
Boolean flag indicating whether this rule is used for matching records or for value comparison only
{% enddocs %}

{% docs stg_deel_payroll_g2n__comparison_rule__source_field %}
Name of the source field (ICP G2N file) being compared. Extracted from 'source_formula' 
{% enddocs %}

{% docs stg_deel_payroll_g2n__comparison_rule__target_field %}
Name of the target field (Client G2N file) being compared. Extracted from 'target_formula'
{% enddocs %}

{% docs stg_deel_payroll_g2n__comparison_rule__created_at %}
Timestamp when the rule was created
{% enddocs %}

{% docs stg_deel_payroll_g2n__comparison_rule__updated_at %}
Timestamp when the rule was updated
{% enddocs %}