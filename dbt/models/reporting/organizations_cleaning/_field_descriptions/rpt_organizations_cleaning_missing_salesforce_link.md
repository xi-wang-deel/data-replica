# rpt_organizations_cleaning_missing_salesforce_link

{% docs rpt_organizations_cleaning_missing_salesforce_link__nb_distinct_admin_email_domain %}
Number of distinct email domains (email part after the '@') in the organization's admin emails list. 
This is used to identify the most frequent email domain in the organization's admin emails.
{% enddocs %}

{% docs rpt_organizations_cleaning_missing_salesforce_link__most_frequent_admin_email_domain %}
Most frequent occurrence of email domain in the organization's admin emails list.
{% enddocs %}

{% docs rpt_organizations_cleaning_missing_salesforce_link__total_nb_profiles_w_email_domain %}
Among client profiles (i.e. profile_type = 'client'), number of them that have the given email domain.
{% enddocs %}

{% docs rpt_organizations_cleaning_missing_salesforce_link__nb_distinct_organizations_from_profiles %}
Among client profiles that have the given email domain (cf `total_nb_profiles_w_email_domain`), 
number of distinct organizations to which they are currently attached to (from `last_organization_id` field)
{% enddocs %}

{% docs rpt_organizations_cleaning_missing_salesforce_link__most_frequent_organization_id_from_profiles %}
Most frequent occurrence of organization id (in `last_organization_id` field) from client profiles that have the 
given email domain
{% enddocs %}
