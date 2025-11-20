SELECT
-- PARTE 1
    -- 1. Suma total de ventas netas
    SUM(T2.UnitPrice * T2.Quantity * (1 - T2.Discount)) AS IngresosTotales,

    -- 2. Conteo de pedidos únicos
    COUNT(DISTINCT T1.OrderID) AS PedidosTotales,

    -- 3. Suma de la cantidad de productos vendidos totales
    SUM(T2.Quantity) AS ProductosVendidosTotales,

    -- 4. Precio Promedio del Pedido
    SUM(T2.UnitPrice * T2.Quantity * (1 - T2.Discount)) / CAST(COUNT(DISTINCT T1.OrderID) AS REAL) AS PrecioPromedioPedido

-- Parte 2. Ventas por mes y año
FROM
    Orders AS T1 -- Tabla principal de pedidos se renombra a "T1"
JOIN
    "Order Details" AS T2 -- Tabla de detalles de productos dentro de los pedidos se renombra como "T2"
    ON T1.OrderID = T2.OrderID; -- Union de tablas por la clave común OrderID

SELECT
    -- 1. Generamos el campo de fecha. (Reemplaza con tu función correcta)
    FORMAT(T1.OrderDate, 'yyyy-MM') AS Anio_Mes, 
    
    -- 2. Sumamos las ventas netas.
    SUM(T2.UnitPrice * T2.Quantity * (1 - T2.Discount)) AS TotalVentas
    
FROM
    Orders AS T1 
JOIN
    -- 3. Cuidado con los corchetes [ ] si usas SQL Server para tablas con espacios
    [Order Details] AS T2 
    ON T1.OrderID = T2.OrderID
    
GROUP BY
    -- 4. ¡Clave! Debes repetir la expresión de fecha completa aquí si el alias falla.
    FORMAT(T1.OrderDate, 'yyyy-MM') 
    
ORDER BY
    Anio_Mes;

-- Parte 3: Top 5 clientes
	SELECT TOP 5
    --  TOP 5 de clientes
    T1.CompanyName AS NombreCliente,
    
    -- Ventas netas generadas por este cliente
    SUM(T3.UnitPrice * T3.Quantity * (1 - T3.Discount)) AS IngresosGenerados
    
FROM
    Customers AS T1 -- Tabla de Clientes
JOIN
    Orders AS T2 ON T1.CustomerID = T2.CustomerID -- Unión de Clientes con sus Pedidos
JOIN
    [Order Details] AS T3 ON T2.OrderID = T3.OrderID --
    
GROUP BY
    T1.CompanyName -- Ingresos por cada cliente
    
ORDER BY
    IngresosGenerados DESC; -- Orden de mayor a menor ingreso

-- Parte 3: Venta por categoría
SELECT
    -- Alias de la columna
    T3.CategoryName AS Categoria,

    -- Ventas netas
    SUM(T2.UnitPrice * T2.Quantity * (1 - T2.Discount)) AS TotalVentas

FROM
    [Order Details] AS T2
JOIN
    Products AS T1 ON T2.ProductID = T1.ProductID
JOIN
    Categories AS T3 ON T1.CategoryID = T3.CategoryID

GROUP BY
    T3.CategoryName -- ¡CLAVE! Agrupamos por el nombre de la columna original y calificado.

ORDER BY
    TotalVentas DESC;

-- Parte 5: Rendimiento de empleados
	SELECT
    -- Concatenación de nombre y apellido del empleado
    T3.FirstName + ' ' + T3.LastName AS NombreEmpleado,
    
    -- Total de pedidos que ha tomado cada empleado
    COUNT(T1.OrderID) AS NumeroPedidos,
    
    -- Ventas netas totales generadas por los pedidos de cada empleado
    SUM(T2.UnitPrice * T2.Quantity * (1 - T2.Discount)) AS VentasTotales
    
FROM
    Orders AS T1 -- Tabla de Pedidos
JOIN
    "Order Details" AS T2 ON T1.OrderID = T2.OrderID -- Valor monetario
JOIN
    Employees AS T3 ON T1.EmployeeID = T3.EmployeeID -- Nombre del vendedor
    
GROUP BY
    T3.FirstName, T3.LastName -- Métricas por cada empleado
    
ORDER BY
    T3.FirstName + ' ' + T3.LastName DESC; -- Mejor vendedor

-- Parte 6: Productos vendidos por país
	SELECT
    -- País al que se envió el pedido
    ShipCountry AS PaisEnvio,
    
    -- Cantidad de productos enviados
    SUM(T2.Quantity) AS TotalProductosEnviados
    
FROM
    Orders AS T1 -- Tabla de Pedidos
JOIN
    "Order Details" AS T2 ON T1.OrderID = T2.OrderID -- Cantidad de productos
    
GROUP BY
    ShipCountry -- Productos enviados por país
    
ORDER BY
    ShipCountry DESC; -- Países con mayor volumen de envío