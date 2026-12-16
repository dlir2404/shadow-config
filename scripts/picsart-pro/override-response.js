const newBody = {
  "status": "success",
    "response": [
        {
            "status": "SUBSCRIPTION_RENEWED",
            "is_trial": false,
            "order_id": "2000000024042003",
            "expire_date": 253380528000,
            "purchase_date": 1051142400,
            "subscription_id": "com.picsart.studio.subscription_pro_3_yearly",
            "original_order_id": "2000000024042003",
            "plan_meta": {
                "permissions": [
                    "premium_tools_standard",
                    "premium_tools_ai"
                ],
                "auto_renew_product_id": "com.picsart.studio.subscription_mac_tier1_pro_yearly",
                "level": 2000,
                "storage_limit_in_mb": 102400,
                "id": "com.picsart.studio.subscription_pro_3_yearly",
                "frequency": "yearly",
                "type": "renewable",
                "scope_id": "full",
                "product_id": "com.picsart.studio.subscription_pro_3_yearly",
                "tier_id": "pro"
            },
            "limitation": {
                "max_count": 10,
                "limits_exceeded": false
            },
            "is_eligible_for_introductory": false,
            "reason": "ok"
        }
    ]
}
$done({ response: {body: JSON.stringify(newBody),status: 200} });