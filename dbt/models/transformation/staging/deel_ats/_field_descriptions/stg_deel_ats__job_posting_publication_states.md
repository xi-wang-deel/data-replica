# stg_deel_ats__job_posting_publication_states

{% docs stg_deel_ats__job_posting_publication_states__job_posting_publication_states_id %}
Primary key
{% enddocs %}

{% docs stg_deel_ats__job_posting_publication_states__created_by_hris_organization_user_id %}
User who created this job posting publication state entry
{% enddocs %}

{% docs stg_deel_ats__job_posting_publication_states__job_posting_publication_id %}
Foreign key to current state of this job posting publication
{% enddocs %}

{% docs stg_deel_ats__job_posting_publication_states__organization_id %}
Foreign key to organizations table
{% enddocs %}

{% docs stg_deel_ats__job_posting_publication_states__error_message %}
Failed job posting publication state error message
{% enddocs %}

{% docs stg_deel_ats__job_posting_publication_states__state_slug %}
Status of the job posting publication, eg. published_basic, published_premium, unpublished, expired
{% enddocs %}

{% docs stg_deel_ats__job_posting_publication_states__created_at %}
Creation timestamp
{% enddocs %}
