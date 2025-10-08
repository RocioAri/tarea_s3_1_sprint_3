 /* Tarea S3.01 - Manipulación de tablas  */
USE transactions;
 
 -- Nivel 1 
 /* Ejercicio 1:
 Tu tarea es diseñar y crear una tabla llamada "credit_card" que almacene detalles cruciales sobre
 las tarjetas de crédito. La nueva tabla debe ser capaz de identificar de manera única cada tarjeta 
 y establecer una relación adecuada con las otras dos tablas ("transaction" y "company"). Después de
 crear la tabla será necesario que ingreses la información del documento denominado "dades_introduir_credit". 
 Recuerda mostrar el diagrama y realizar una breve descripción del mismo.
*/
	
CREATE TABLE IF NOT EXISTS credit_card (
        id VARCHAR(20) NOT NULL,
        iban VARCHAR(50),
        pan VARCHAR(20),
        pin VARCHAR(4),
        cvv VARCHAR(3),
        expiring_date VARCHAR(20), 
        PRIMARY KEY (id)       
    );
	-- Añadimos los datos: datos_introducir_sprint3_credit.sql a la tabla credit_card
	
ALTER TABLE transaction
ADD FOREIGN KEY (credit_card_id) REFERENCES credit_card(id);

UPDATE credit_card
SET expiring_date = STR_TO_DATE(expiring_date, '%m/%d/%y');
ALTER TABLE credit_card
MODIFY COLUMN expiring_date DATE;


/* Ejercicio 2: El departamento de Recursos Humanos ha identificado un error en el número de cuenta asociado a la tarjeta de crédito con ID CcU-2938. 
La información que debe mostrarse para este registro es: TR323456312213576817699999. Recuerda mostrar que el cambio se realizó */
	
SELECT *
FROM credit_card
WHERE id = 'CcU-2938'; 
    -- Actualización  del registro:
UPDATE credit_card
SET iban = 'TR323456312213576817699999'
WHERE id = 'CcU-2938'; 
	-- Comprobación:
SELECT *
FROM credit_card
WHERE id = 'CcU-2938';
	-- El IBAN cambió a 'TR323456312213576817699999' 


/* Ejercicio 3:
En la tabla "transaction" ingresa una nueva transacción con la siguiente información:

Id	108B1D1D-5B23-A76C-55EF-C568E49A99DD
credit_card_id	CcU-9999
company_id	b-9999
user_id	9999
lat	829.999
longitude	-117.999
amount	111.11
declined	0 */
	
SELECT COUNT(*) -- Registros antes de la adición:
FROM transaction; -- output sale de 100000 registros
	
SET foreign_key_checks = 0; -- Adición:
INSERT INTO transaction (id, credit_card_id, company_id, user_id, lat, longitude, amount, declined) VALUES ('108B1D1D-5B23-A76C-55EF-C568E49A99DD', 'CcU-9999', 'b-9999', '9999', '829.999', '-117.999', '111.11', '0');
SET foreign_key_checks = 1;
    -- Comprobación:
SELECT COUNT(*)
FROM transaction; -- el output sale de 100001 registros, por tanto se ha añadido 1 registro

SELECT *
FROM transaction
WHERE credit_card_id = 'CcU-9999';


/* Ejercicio 4:
Desde recursos humanos te solicitan eliminar la columna "pan" de la tabla credit_card. Recuerda mostrar el cambio realizado. */

DESCRIBE credit_card; 
 
ALTER TABLE credit_card
DROP COLUMN pan;
	-- Muestro el cambio:
DESCRIBE credit_card; -- 5 filas, una columna menos
SELECT *
FROM credit_card; 


 -- Nivel 2
 
 /* Ejercicio 1:
  Elimina de la tabla transaction el registro con ID 000447FE-B650-4DCF-85DE-C7ED0EE1CAAD de la base de datos */


SELECT *
FROM transaction; -- El output son 100001 registros
SELECT *
FROM transaction
WHERE id = '000447FE-B650-4DCF-85DE-C7ED0EE1CAAD';

DELETE FROM transaction
WHERE id = '000447FE-B650-4DCF-85DE-C7ED0EE1CAAD';
	-- Comprobación:
SELECT *
FROM transaction; -- El output son 100000 registros
SELECT *
FROM transaction
WHERE id = '000447FE-B650-4DCF-85DE-C7ED0EE1CAAD'; -- El output son cero registros


/* Ejercicio 2:
 La sección de marketing desea tener acceso a información específica para realizar análisis y estrategias efectivas. Se ha solicitado
 crear una vista que proporcione detalles clave sobre las compañías y sus transacciones. Será necesaria que crees una vista llamada
 VistaMarketing que contenga la siguiente información: Nombre de la compañía. Teléfono de contacto. País de residencia. Promedio
 de compra realizado por cada compañía. Presenta la vista creada, ordenando los datos de mayor a menor media de compra. */
	
CREATE VIEW vista_marketing AS 
SELECT c.company_name, c.phone, c.country, ROUND(AVG(t.amount), 2) AS transaction_average
FROM company AS c
JOIN transaction AS t
ON c.id = t.company_id
WHERE t.declined = 0
GROUP BY c.company_name, c.phone, c.country
ORDER BY transaction_average DESC;

	-- Comprobación:
SELECT * FROM transactions.vista_marketing;


/* Ejercicio 3:
Filtra la vista VistaMarketing para mostrar sólo las compañías que tienen su país de residencia en "Germany" */
SELECT *
FROM vista_marketing
WHERE country = 'Germany'; 


 -- Nivel 3
 
 /* Ejercicio 1:
 La semana próxima tendrás una nueva reunión con los gerentes de marketing. Un compañero de tu equipo realizó modificaciones en la base de datos, pero no recuerda cómo las realizó. 
 Te pide que le ayudes a dejar los comandos ejecutados para obtener el siguiente diagrama:
 */


-- Primero cargamos estructura de datos con "estructura datos user.sql" y datos con "datos introducir sprint3 user.sql"


	-- 1. Modifico tabla company: elimino columna company.website
ALTER TABLE company DROP COLUMN website;

	-- 2. Modifico tabla user:	
RENAME TABLE user TO data_user; -- Renombro tabla 'user' a 'data_user'

ALTER TABLE data_user RENAME COLUMN email TO personal_email; -- renombro la columna email a personal_email
ALTER TABLE data_user MODIFY COLUMN id INT; -- cambio el tipo de dato de columna id de CHAR(10) a INT

INSERT INTO data_user (id) VALUES ('9999'); -- Meto una fila con 1 solo valor, id, de 9999 por la transaccion que habíamos añadido en el ejercicio 3 - nivel 1.

-- 3. Modifico tabla transaction: cambio longitud tipo dato del campo credit_card_id a 20, que es compatible con el tipo de dato y longitud de id de la tabla credit_card
ALTER TABLE transaction MODIFY COLUMN credit_card_id VARCHAR (20); 

-- 4. Modifico tabla credit_card:
	-- Cambiar tipo dato de cvv de VARCHAR(3) a INT
    -- Añadir campo fecha actual, tipo DATE
ALTER TABLE credit_card MODIFY COLUMN cvv INT; 
ALTER TABLE credit_card ADD fecha_actual TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP; 

-- 5. Creo relación entre 'data_user' y 'transaction'

ALTER TABLE transaction
ADD CONSTRAINT fk_user FOREIGN KEY (user_id) REFERENCES data_user(id);
 
 /* Ejercicio 2:
La empresa también os pide crear una vista llamada "InformeTecnico" que contenga la siguiente información:
 ID de la transacción
 Nombre del usuario/a
 Apellido del usuario/a
 IBAN de la tarjeta de crédito usada.
 Nombre de la compañía de la transacción realizada.
 Asegúrese de incluir información relevante de las tablas que conoceréis y utilice alias para cambiar de nombre columnas según
 sea necesario.
 Muestra los resultados de la vista, ordena los resultados de forma descendente en función de la variable ID de transacción.*/

	
SET foreign_key_checks = 0;
ALTER TABLE transaction
ADD FOREIGN KEY (user_id) REFERENCES user(id);
SET foreign_key_checks = 1;
	-- Crear la vista
CREATE VIEW informe_tecnico AS
SELECT t.id AS transaction_id, du.name AS user_name, du.surname AS user_surname, cc.iban AS credit_card_iban, c.company_name AS company_name
FROM transaction AS t
JOIN data_user AS du
ON du.id = t.user_id
JOIN company AS c
ON c.id = t.company_id
JOIN credit_card AS cc
ON cc.id = t.credit_card_id
WHERE t.declined = 0
ORDER BY transaction_id ASC;
	-- Comprobación:
SELECT * FROM transactions.informe_tecnico;



