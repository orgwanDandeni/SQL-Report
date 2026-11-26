/* ============================================================
SQL Bootcamp | SIYAQ
معسكر من البيانات إلى القرار
ملف المشروع | تقرير مدير المتجر
============================================================ */

/*
ارجوان دنديني - محللة بيانات
*/

/* ============================================================
اليوم الأول | القسم 1 | تعريف المتجر
============================================================ */

select product_name, price, ROUND(price * 1.15, 2) as price_with_vat
from products;

/*
تم عرض أسعار المنتجات قبل الضريبة وبعد إضافة ضريبة
القيمة المضافة بنسبة 15%، مما يتيح مقارنة السعر الأساسي
بسعر البيع شاملاً الضريبة
*/

select distinct category from products;

/*
يشمل المتجر ست تصنيفات:
Sports
Electronics
Accessories
Home
Books
Fashion
*/

select distinct status from orders;

/*
حالات الطلبات في المتجر اربع: مكتمل - قيد الانتظار - ملغي - مرتجع
*/

/* ============================================================
اليوم الثاني | القسم 2 | قوائم الحملات
============================================================ */

select * from customers
where city in ('Riyadh', 'Jeddah')
and email is not null;

/*
تم تحديد 55 عميلاً من مدينتي الرياض وجدة لديهم
عناوين بريد إلكتروني مسجلة، ويمكن الاستفادة من هذه
القائمة في إعداد حملات تسويقية عبر البريد الإلكتروني
*/

select product_name, stock_quantity from products
where stock_quantity < 30
order by stock_quantity;

/*
يوجد 8 منتجات تقل كمياتها المتاحة في المخزون عن 30 قطعة
*/

select * from products
where category = 'Electronics'
order by price desc, product_id limit 5;

/*
اغلى خمس منتجات في فئة الالكترونيات بالترتيب:
Smartphone Alpha
Tablet Air
Smartphone Mini
Smartwatch Fit
Portable SSD
*/

/* ============================================================
اليوم الثالث | القسم 3 | المؤشرات وجودة البيانات
============================================================ */

select status, count(order_id) as total_orders, count(distinct customer_id) as total_customers
from orders group by status;

/*
توزعت الطلبات حسب حالتها كالتالي:
- الطلبات المكتملة: 347 طلباً من 123 عميلاً
- الطلبات قيد الانتظار: 56 طلباً من 49 عميلاً
- الطلبات المرتجعة: 26 طلباً من 23 عميلاً
- الطلبات الملغاة: 71 طلباً من 57 عميلاً

قد يظهر العميل نفسه في أكثر من حالة نتيجة امتلاكه
طلبات متعددة بحالات مختلفة
*/

select city, count(customer_id) as total_customer
from customers group by city
order by total_customer desc;

/*
يتوزع العملاء على 12 منطقه
اعلى ثلاث مناطق تركيزا بالعملاء هي:
الرياض 34 عميل - جدة 26 عميل - الدمام 14 عميل
*/

SELECT COALESCE(NULLIF(INITCAP(TRIM(city)), ''), 'Unknown') AS clean_city,
COUNT(DISTINCT LOWER(TRIM(email))) AS unique_emails
FROM raw_signups
GROUP BY COALESCE(NULLIF(INITCAP(TRIM(city)), ''), 'Unknown')
ORDER BY unique_emails DESC;

/*
بعد تنظيف أسماء المدن وتوحيد طريقة كتابتها، تم تحديد 9 
مجموعات للمدن، مع تجميع القيم الفارغة أو غير المحددة
ضمن فئة Unknown

كما تم حساب عدد عناوين البريد الإلكتروني الفريدة داخل
كل مجموعة من المدن، مما يساعد على تقييم توزيع بيانات
التسجيلات وجودتها
*/

/* ============================================================
اليوم الرابع | القسم 4 | المبيعات والمخزون
============================================================ */

SELECT DATE_TRUNC('month', o.order_date)::DATE AS sales_month,
SUM(oi.quantity * oi.unit_price) AS monthly_revenue
FROM orders AS o
JOIN order_items AS oi ON o.order_id = oi.order_id
WHERE o.status = 'completed'
GROUP BY DATE_TRUNC('month', o.order_date)
ORDER BY monthly_revenue DESC;

/*
أظهرت النتائج تبايناً في الإيرادات الشهرية خلال الفترة
من يناير إلى أكتوبر، حيث ارتفعت الإيرادات من حوالي 18 
ألف ريال في يناير إلى حوالي 26 ألف ريال في أكتوبر

تم احتساب الإيرادات اعتماداً على قيمة المنتجات في
الطلبات المكتملة فقط، مما يوفر مؤشراً على أداء المبيعات
الفعلية خلال الفترة
*/

SELECT c.city, SUM(oi.quantity * oi.unit_price) AS total_revenue,
COUNT(DISTINCT o.order_id) AS completed_orders
FROM customers AS c
JOIN orders AS o ON c.customer_id = o.customer_id
JOIN order_items AS oi ON o.order_id = oi.order_id
WHERE o.status = 'completed'
GROUP BY c.city
ORDER BY total_revenue DESC LIMIT 5;

/*
أظهرت النتائج تصدر الرياض قائمة المدن من حيث الإيرادات
تليها جدة ثم الدمام والمدينة والخبر

تراوحت الإيرادات المحققة في هذه المدن بين 14,482.25
و50,943.20 ريال، وذلك اعتماداً على الطلبات المكتملة فقط
*/

SELECT p.category, SUM(oi.quantity * (p.price - oi.unit_price)) AS total_discount
FROM orders AS o
JOIN order_items AS oi ON o.order_id = oi.order_id
JOIN products AS p ON oi.product_id = p.product_id
WHERE o.status = 'completed'
GROUP BY p.category;

/*
تم حساب إجمالي الخصومات الممنوحة لكل فئة من المنتجات
في الطلبات المكتملة، باستخدام الفرق بين سعر المنتج
وسعر الوحدة الفعلي مضروباً في الكمية

سجلت الإلكترونيات أعلى قيمة خصومات بحوالي 4,720 ريال،
تليها فئة المنزل بحوالي 1,865 ريال، ثم الرياضة بحوالي
1,065 ريال، والإكسسوارات بحوالي 770 ريال، والموضة
بحوالي 730 ريال، وأخيراً الكتب بحوالي 450 ريال

تشير النتائج إلى تركز الجزء الأكبر من الخصومات في
فئة الإلكترونيات
*/

SELECT p.product_name, p.stock_quantity, SUM(oi.quantity) AS total_sold
FROM products AS p
JOIN order_items AS oi ON p.product_id = oi.product_id
JOIN orders AS o ON oi.order_id = o.order_id
WHERE p.stock_quantity < 30 AND o.status = 'completed'
GROUP BY p.product_id, p.product_name, p.stock_quantity
HAVING SUM(oi.quantity) > 10
ORDER BY p.stock_quantity ASC;

/*
أظهرت النتائج وجود 7 منتجات يقل مخزونها عن 30 قطعة،
وفي الوقت نفسه تجاوز إجمالي مبيعات كل منها 10 قطع
ضمن الطلبات المكتملة

تشمل هذه المنتجات:
Dumbbell Set - Cotton T-shirt - Standing Desk -
Football - Bag - Smartwatch Fit - Yoga Mat
*/

/* ============================================================
اليوم الخامس | القسم 5 | العملاء والمخاطر
============================================================ */

SELECT c.city, COUNT(o.order_id) AS total_orders,
COUNT(CASE WHEN o.status = 'cancelled' THEN 1 END) AS cancelled_orders,
ROUND(
COUNT(CASE WHEN o.status = 'cancelled' THEN 1 END) * 100.0 / NULLIF(COUNT(o.order_id), 0), 2
) AS cancellation_rate
FROM customers AS c
JOIN orders AS o ON c.customer_id = o.customer_id
GROUP BY c.city
ORDER BY cancellation_rate DESC;

/*
أظهرت النتائج تفاوتاً في معدلات إلغاء الطلبات بين المدن،
حيث سجلت المدينة أعلى معدل إلغاء بنسبة 24.39%،
بينما سجلت مكة أقل معدل بنسبة 8.82%
*/

WITH category_city_revenue AS (
select p.category, c.city, SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM customers AS c
JOIN orders AS o ON c.customer_id = o.customer_id
JOIN order_items AS oi ON o.order_id = oi.order_id
JOIN products AS p ON oi.product_id = p.product_id
WHERE o.status = 'completed'
GROUP BY p.category, c.city),
ranked_cities AS (
SELECT category, city, total_revenue, ROW_NUMBER() 
OVER ( PARTITION BY category ORDER BY total_revenue DESC) AS city_rank
FROM category_city_revenue)
SELECT category, city, total_revenue
FROM ranked_cities
WHERE city_rank = 1
ORDER BY total_revenue;

/*
أظهرت النتائج تصدر مدينة الرياض قائمة المدن الأعلى
إيراداً في جميع فئات المنتجات الست
*/

WITH customer_spending AS (
SELECT c.customer_id, SUM(oi.quantity * oi.unit_price) AS total_spending
FROM customers AS c
JOIN orders AS o ON c.customer_id = o.customer_id
JOIN order_items AS oi ON o.order_id = oi.order_id
WHERE o.status = 'completed'
GROUP BY c.customer_id),
customer_segments AS (
SELECT customer_id, total_spending,
CASE
WHEN total_spending >= 2000 THEN 'VIP'
WHEN total_spending >= 500 THEN 'Regular'
ELSE 'New / Low spend'
END AS customer_segment
FROM customer_spending)
SELECT customer_segment, COUNT(customer_id) AS customer_count, SUM(total_spending) AS segment_spending
FROM customer_segments
GROUP BY customer_segment;

/*
تم تقسيم العملاء إلى ثلاث شرائح بناءً على إجمالي
إنفاقهم في الطلبات المكتملة:

VIP: العملاء الذين بلغ إنفاقهم 2,000 ريال أو أكثر
Regular: العملاء الذين تراوح إنفاقهم بين 500 وأقل
من 2,000 ريال
New / Low spend: العملاء الذين يقل إنفاقهم عن 500 ريال

أظهرت النتائج أن فئة Regular هي الأكبر من حيث العدد
بواقع 65 عميلاً، بينما حققت فئة VIP أعلى إجمالي إنفاق
بما يتجاوز 113 ألف ريال
*/

/* ============================================================
التوصيات
============================================================ */

/*
الملاحظة: أظهرت النتائج أن الرياض تتصدر الإيرادات في جميع فئات المنتجات، كما أن فئة VIP 
تحقق أعلى إنفاق إجمالي يتجاوز 113 ألف ريال، بينما تمثل فئة Regular الشريحة الأكبر من العملاء بعدد 65 عميلاً

التوصية: يُنصح بتوجيه الحملات التسويقية نحو العملاء ذوي القيمة العالية، مع إطلاق برامج ولاء وعروض حصرية لعملاء VIP، 
والعمل على تحويل عملاء Regular إلى هذه الفئة من خلال الحوافز والعروض المرتبطة بسلوكهم الشرائي. كما يمكن استغلال تفوق الرياض 
في المبيعات لتعزيز الحملات التسويقية فيها، واختبار فرص التوسع في المدن الأخرى

الهدف: زيادة الإيرادات، ورفع معدل الاحتفاظ بالعملاء، وتحسين القيمة الشرائية للعميل
*/

/*
الملاحظة: أظهرت نتائج تحليل المخزون وجود 7 منتجات منخفضة المخزون (أقل من 30 قطعة) مع تجاوز مبيعات كل منها 10 قطع، 
ومن أبرزها Dumbbell Set وCotton T-shirt وStanding Desk. وهذا يشير إلى احتمالية نفاد المنتجات ذات الطلب الفعلي

التوصية: يُنصح بإعطاء الأولوية لإعادة طلب المنتجات السبعة بناءً على معدلات بيعها الحالية، 
مع وضع حد أدنى للمخزون (Reorder Point) لكل منتج، ومراقبة مستويات المخزون بشكل دوري. كما يُفضل ربط قرارات الشراء 
ببيانات المبيعات الفعلية لتجنب نقص المنتجات أو تراكم المخزون غير النشط

الهدف: تقليل احتمالية نفاد المنتجات، وتلبية الطلب، وتحسين كفاءة إدارة رأس المال والمخزون
*/

/*
الملاحظة: أظهرت النتائج تفاوتاً في معدلات إلغاء الطلبات بين المدن، حيث سجلت المدينة أعلى معدل إلغاء بنسبة 24.39%، 
مقابل 8.82% في مكة. ويشير هذا التفاوت إلى وجود عوامل محتملة تؤثر على إتمام الطلبات في بعض المناطق

التوصية: يُنصح بإجراء تحليل تفصيلي لأسباب إلغاء الطلبات في المدن ذات المعدلات المرتفعة، مع مراجعة عوامل 
مثل تكاليف الشحن، ومدة التوصيل، وتوفر المنتجات، وتجربة الدفع. وبعد تحديد الأسباب، يمكن تطبيق 
إجراءات تحسين موجهة لكل مدينة ومراقبة معدل الإلغاء بشكل شهري لقياس أثر التغييرات

الهدف: تقليل الطلبات الملغاة، وتحسين تجربة العملاء، وزيادة نسبة الطلبات المكتملة والإيرادات المحققة
*/