{% set extension_keyword = 
    ["10 hours ago", 
        "Full-time",
        "No degree mentioned",
        "Dental insurance",
        "Paid time off",
        "Health insurance"]
 %}

WITH source AS (
    SELECT *
    FROM {{ source('jobs', 'raw_job_postings') }}
    WHERE error IS NOT TRUE
),
parsed AS (
    SELECT *, FROM_JSON(job_extensions_raw, 'array<string>') AS job_extension
    FROM source
)

SELECT 
    -- ids + scrape metadata
    job_id,
    search_term,
    search_date,
    search_time AS searched_at,
    search_location,

    -- posting attributes
    job_title,
    TRIM(company_name) AS company_name,
    job_location,
    REGEXP_REPLACE(job_via, '^via ', '') AS source_platform,  -- 'via LinkedIn' scraper artifact, ~6.3k rows
    job_schedule_type,
    job_work_from_home,
    job_posted_at,    

    {% for keyword in extension_keyword -%}
        ARRAY_CONTAINS(job_extension,
        "{{keyword}}") AS has_{{keyword | lower | replace(' ', '_') | replace('-', '_')}}
        {{- "," if not loop.last }}
    {% endfor %}
FROM parsed 