-- Active: 1755689886103@@127.0.0.1@5433@miscompras@miscompras

CREATE OR REPLACE FUNCTION miscompras.trg_descuenta_stock()
RETURNS TRIGGER LANGUAGE plpgsql AS
$$
BEGIN
    UPDATE miscompras.productos
    SET cantidad_stock = GREATEST(0, cantidad_stock - NEW.cantidad)
    WHERE id_producto = NEW.id_producto;
    RETURN NEW;
END;
$$;


DROP TRIGGER IF EXISTS compras_productos_descuento_stock ON micompras.compras_productos;

CREATE TRIGGER compras_productos_descuento_stock
AFTER INSERT ON miscompras.compras_productos
FOR EACH ROW EXECUTE FUNCTION miscompras.trg_descuenta_stock();
