# dim_deel_org_structure


{% docs dim_deel_org_structure__department_tier_2 %}
The second department in the department route hierarchy
{% enddocs %}

{% docs dim_deel_org_structure__department_tier_3 %}
The third department in the department route hierarchy
{% enddocs %}

{% docs dim_deel_org_structure__department_tier_4 %}
The fourth department in the department route hierarchy
{% enddocs %}

{% docs dim_deel_org_structure__department_tier_5 %}
The fifth department in the department route hierarchy
{% enddocs %}

{% docs dim_deel_org_structure__department %}
The worker department
{% enddocs %}

{% docs dim_deel_org_structure__finance_department %}
In what Finance Department the worker belongs to
{% enddocs %}

{% docs dim_deel_org_structure__department_route %}
The hierarchy structure of the departments. Each entry in the department route is called tier, that can go to 1 to 5 tiers.
{% enddocs %}

{% docs dim_deel_org_structure__department_top_level %}
The top level department in the department hierarchy. Some examples are: R&D, S&M, G&A
{% enddocs %}

{% docs dim_deel_org_structure__division %}
Org structure which will be used to map General Manager Business Units. This will be used to map workers who fall outside of direct orgs/reporting lines but support GM-led initiatives
{% enddocs %}

{% docs dim_deel_org_structure__count_indirect_reports %}
The number of indirect reports a manager has. An indirect report is defined as someone who reports to any manager in the manager route who is not their direct manager.
{% enddocs %}

{% docs dim_deel_org_structure__organizational_depth %}
The number of layers between the worker and the CEO. The distance from the CEO to themself is 0. The distance from the CEO to their direct reports is 1, and so forth.
{% enddocs %}

{% docs dim_deel_org_structure__total_reports %}
The sum of the span of control (direct reports) and indirect reports.
{% enddocs %}
