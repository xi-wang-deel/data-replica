{% docs company_size_segment %}

Segment of company size. This data is fetched from Salesforce.

| Segment               | description                                      |
|-----------------------|--------------------------------------------------|
| 1. Lower SMB: 1-50    | Company employee count ranges between 1 - 50     |
| 2. Upper SMB: 51-200  | Company employee count ranges between 51 - 200   |
| 3. Lower MM: 201-500  | Company employee count ranges between 201 - 500  |
| 4. Upper MM: 501-2000 | Company employee count ranges between 501 - 2000 |
| 5. Ent: 2000+         | Company employee count is over 2000              |
| N/A                   | Company employee count is NULL on SFDC           |
| No SF Data            | There is no data on SFDC about organization      |

{% enddocs %}

{% docs channel %}

| Channel           | description                                                                  |
|-------------------|------------------------------------------------------------------------------|
| linkedin_paid_ads | All types of paid advertisement on LinkedIn                                  |
| google_paid_ads   | All types of paid advertisement on Google, includes Search, Display, Youtube |
| facebook_paid_ads | All types of paid advertisement on Facebook, includes Instagram              |
| twitter_paid_ads  | All types of paid advertisement on Twitter                                   |
| bing_paid_ads     | All types of paid advertisement on Bing, Microsoft Ads                       |

{% enddocs %}

{% docs campaign_region %}

Region of campaign. It is extracted from campaign name or country info by marketing platform.

| Region        | description                             |
|---------------|-----------------------------------------|
| APAC          | Asia-Pacific                            |
| EMEA          | Europe, Middle East and Africa          |
| Africa        | Africa                                  |
| LATAM         | Latin America                           |
| NAM           | North America                           |
| Rest of World | Any other region if it can be definable |
| Worldwide     | Worldwide                               |
| not_matched   | It is not possible to identify region   |

{% enddocs %}

{% docs campaign_type %}

Type of campaign. It is extracted from campaign name.

| Type            | description                                                           |
|-----------------|-----------------------------------------------------------------------|
| branding        | Campaigns with branding purposes                                      |
| calculate       | Campaigns that promotes content like calculator                       |
| download        | Campaigns that promotes gated assets and encourage people to download |
| events          | Campaigns that promotes events                                        |
| jobs            | Campaigns that promotes jobs                                          |
| prospecting     | Campaigns that purpose to generate new prospect customers             |
| retargeting     | Campaigns that retarget existing website users                        |
| search-brand    | Search campaigns that target brand keywords(Deel)                     |
| search-nonbrand | Search campaigns that target non-brand keywords                       |
| traffic         | Campaigns that drive traffic to website                               |
| webinar         | Campaigns that promotes webinar                                       |
| other           | If it doesnt fall into any type                                       |

{% enddocs %}

{% docs campaign_group %}

Campaign type group. It is grouped from campaign_type.

| Type Group      | description                                                                           |
|-----------------|---------------------------------------------------------------------------------------|
| acquisition     | If campaign_type in ('prospecting', 'search-brand', 'retargeting', 'search-nonbrand') |
| awareness       | If campaign_type in ('branding', 'events', 'jobs')                                    |
| consideration   | If campaign_type in ('download', 'calculate', 'traffic', 'webinar')                   |
| other           | If it doesnt fall into any group                                                      |

{% enddocs %}

{% docs lead_status %}

| Lead Status         | description                                               |
|---------------------|-----------------------------------------------------------|
| Qualified           | Lead is qualified to proceed as opportunity.              |
| Unqualified         | Lead is not qualified to proceed as opportunity.          |
| New                 | Lead is newly created.                                    |
| Interested          | Lead is interested in Deel product.                       |
| Working             | An agent is working on lead.                              |
| Nurture             | -                                                         |
| Bad Contact Info    | Agent couldn't reach to lead because of bad contact info. |
| Approaching         | Agent is approaching to the lead.                         |
| Unresponsive        | Lead is not responsive.                                   |
| Converted           | Lead is converted to opportunity.                         |
| Cold / Not Started  | Sales process is not started yet.                         |

{% enddocs %}

{% docs opp_stage_name %}

Status of opportunity on salesforce.

| Stage Name               | description                                                    |
|--------------------------|----------------------------------------------------------------|
| Closed Lost              | Opportunity is closed. Prospect is lost.                       |
| Closed Won               | Opportunity is closed. Sales process is done. Prospect is won. |
| Evaluation               | Prospect is evaluating the product.                            |
| Interest                 | Prospect is interested in Deel product.                        |
| Proposal \ Negotiation   | Pricing proposal is sent. Working on negotiation.              |
| Onboarding               | Prospect is on onboarding stage to Deel product.               |
| Mutual Agreement         | -                                                              |
| Unqualified              | Prospect is not qualified enough to proceed sales process.     |
| First Client to Deel     | It is first client to Deel.                                    |

{% enddocs %}

{% docs channel_touch %}

| Channel           | description                                                                  |
|-------------------|------------------------------------------------------------------------------|
| partnerships      | If partner_ref_code is not null                                              |
| self_signup       | Lead is created via self signup flow. If lead_source = Inbound-Self Signup   |
| intercom          | If lead_source = Inbound-Intercom                                            |
| webinar           | If lead_source = Inbound-Webinar or Inbound - Webinar                        |
| event             | If lead_source = Inbound-Event or Inbound - Event                            |
| g2                | If lead_source = Inbound-G2                                                  |
| other             | If SFDC lead doesnt have record on Heap side. is_heap_joined = 0             |
| linkedin_paid_ads | All types of paid advertisement on LinkedIn                                  |
| google_paid_ads   | All types of paid advertisement on Google, includes Search, Display, Youtube |
| facebook_paid_ads | All types of paid advertisement on Facebook, includes Instagram              |
| twitter_paid_ads  | All types of paid advertisement on Twitter                                   |
| bing_paid_ads     | All types of paid advertisement on Bing, Microsoft Ads                       |
| organic_core      | Organic search engine traffic to main website, not to blog or resources      |
| organic_content   | Organic search engine traffic to blog or resources, not to main website      |
| organic_social    | Non paid traffic from social media                                           |
| capterra          | All types of traffic from Capterra                                           |
| quora_paid_ads    | All types of paid advertisement on Quora                                     |
| affiliates        | All types of traffic from affiliates                                         |
| other_paid_ads    | Any other paid advertisement but doesnt fall into any channel definition     |
| sendgrid_email    | All types of traffic from SendGrid                                           |
| blog_banners      | All types of traffic from our blog pages                                     |
| trustpilot        | All traffic from Trustpilot                                                  |
| organic_twitter   | Non paid traffic from twitter                                                |
| reddit_paid_ads   | All types of paid advertisement on Reddit                                    |
| long_tail         | Fallback category for Heap session if it doesnt fall into any other bucket   |

{% enddocs %}


