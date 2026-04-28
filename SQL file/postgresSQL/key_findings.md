# 📊 Key Business Insights  
## E-Commerce Customer Behaviour Analysis — Olist Dataset

---

## 🎯 Objective
To analyze customer behavior, delivery performance, and revenue patterns to identify key business opportunities and risks.

---

## 🔍 1. Customer Retention is Critically Low

- ~97% of customers made only **one purchase**
- Returning customers form a very small segment
- Loyal customers (4+ orders) are almost negligible

**Insight:**  
The business is highly dependent on **new customer acquisition**, not retention.

**Recommendation:**  
- Implement retention strategies (email campaigns, discounts)
- Introduce loyalty or rewards programs
- Encourage second purchase within 30 days

---

## 🔍 2. Delivery Delays Severely Impact Customer Satisfaction

| Delivery Status | Avg Rating |
|----------------|-----------|
| On Time        | ~4.2      |
| Late           | ~2.8      |

- ~8% of orders were delivered late  
- Remote states (AM, RR, AP) show highest delays  

**Insight:**  
Late delivery reduces customer ratings by ~1.4 points → major trust issue

**Recommendation:**  
- Provide realistic delivery estimates  
- Improve logistics in high-delay regions  
- Avoid over-promising delivery times  

---

## 🔍 3. Revenue is Dominated by Credit Card Payments

- ~74% of total revenue comes from **credit card payments**
- Installment payments (10–12 months) result in **higher order value**

**Insight:**  
Flexible payment options drive higher spending

**Recommendation:**  
- Promote EMI / installment options  
- Highlight financing on high-value products  

---

## 🔍 4. Revenue is Highly Concentrated Among Few Sellers

- Top 10% sellers generate **60%+ revenue**
- Platform is dependent on a small seller group

**Insight:**  
High seller concentration creates business risk

**Recommendation:**  
- Build a “Top Seller Program”  
- Provide incentives and visibility to high performers  
- Monitor underperforming sellers  

---

## 🔍 5. High Freight Cost Impacts Product Profitability

Categories with high freight %:

- Office Furniture (~35%)
- Garden Tools (~32%)
- Sports & Leisure (~29%)

**Insight:**  
High shipping cost reduces competitiveness and conversions

**Recommendation:**  
- Optimize logistics cost for bulky products  
- Offer free shipping thresholds  
- Bundle products to reduce per-unit shipping cost  

---

## 🔍 6. Strong Revenue Growth Trend

- Revenue grew ~3x between 2017–2018  
- Consistent monthly growth (~10–12%)  
- Peak observed during **November (Black Friday)**  

**Insight:**  
Business shows strong growth with seasonal spikes

**Recommendation:**  
- Invest more in seasonal campaigns  
- Prepare inventory and logistics for peak periods  

---

## 🔍 7. High-Value Customers at Risk of Churn

- Top 20% customers identified  
- No purchase in last 6+ months  

**Insight:**  
Loss of high-value customers directly impacts revenue

**Recommendation:**  
- Run targeted win-back campaigns  
- Offer personalized deals  
- Re-engage inactive high spenders  

---

## 🏁 Final Conclusion

- Customer retention is the **biggest improvement opportunity**
- Delivery performance directly affects **customer satisfaction**
- Revenue depends heavily on **top customers and sellers**
- Logistics and pricing optimization can increase profitability

---

## 🛠️ Technical Highlights

- Optimized SQL queries using **pre-aggregation techniques**
- Prevented **MySQL Error 2013 (connection loss)**
- Used:
  - CTEs
  - Window functions (LAG, NTILE, RANK)
  - Multi-table joins
  - Indexing for performance
- Built scalable queries for **large datasets**

---

## 👤 Author  
**Ashutosh Gupta**  
E-Commerce Customer Behaviour Analysis Project