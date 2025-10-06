# rpt_organizations_cleaning_duplicates

{% docs rpt_organizations_cleaning_duplicates__most_frequent_email_domain %}
Among all the emails listed in the `organization_admin_emails` column, part after the `@` which is the most recurrent
{% enddocs %}

{% docs rpt_organizations_cleaning_duplicates__has_duplicates %}
Boolean that indicates if the organization has duplicates.
Two (or more) organizations as considered duplicates if they share the same most_frequent_email_domain. 
If email domain is listed in the `organizations_duplicates_email_domains_to_exclude` 
then it is ignored (not considered duplicate)
{% enddocs %}

{% docs rpt_organizations_cleaning_duplicates__is_dead_organization %}
Boolean that indicates if the organization is considered dead: organization that is duplicated, created more 
than 6 months ago, with only 1 admin, zero or one entity, no revenue and no contract.
These organizations should be cleaned up
{% enddocs %}

{% docs rpt_organizations_cleaning_duplicates__non_dead_duplicates_organizations %}
For a given dead organization, array that contains the list of duplicates non-dead organizations 
{% enddocs %}
