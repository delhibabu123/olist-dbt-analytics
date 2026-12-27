with source as (
    select * from {{ source('olist_raw', 'OLIST_PRODUCT_CATEGORY_NAME') }}
),

renamed as (
    select
        c1 as product_category_name,
        c2 as product_category_name_english
    from source
    where c1 !='product_category_name'
)

select * from renamed
