using Datos;
using Dominio;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Negocio
{
    public class ProveedorNegocio
    {
        public List<Proveedor> listar()
        {
            List<Proveedor> lista = new List<Proveedor>();
            ConexionDatos datos = new ConexionDatos();

            try
            {
                datos.setearConsulta("SELECT Id, RazonSocial, Cuit, Email, Telefono, Activo FROM PROVEEDORES");
                datos.ejecutarLectura();

                while(datos.Lector.Read())
                {
                    Proveedor aux = new Proveedor();
                    aux.Id = (int)datos.Lector["Id"];
                    aux.RazonSocial = (string)datos.Lector["RazonSocial"];
                    aux.Cuit = (string)datos.Lector["Cuit"];
                    aux.Email = (string)datos.Lector["Email"];
                    aux.Telefono = (string)datos.Lector["Telefono"];
                    aux.Activo = (bool)datos.Lector["Activo"];

                    lista.Add(aux);
                }
                return lista;
            }
            catch (Exception ex)
            {

                throw ex;
            }
            finally
            {
                datos.cerrarConexion();
            }
        }
        public List<Proveedor> listarConSP()
        {
            List<Proveedor> lista = new List<Proveedor>();
            ConexionDatos datos = new ConexionDatos();
            try
            {
                datos.setearProcedimiento("listarProveedores");
                datos.ejecutarLectura();

                while(datos.Lector.Read())
                {
                    Proveedor aux = new Proveedor();
                    aux.Id = (int)datos.Lector["Id"];
                    aux.RazonSocial = (string)datos.Lector["RazonSocial"];
                    aux.Cuit = (string)datos.Lector["Cuit"];
                    aux.Email = (string)datos.Lector["Email"];
                    aux.Telefono = (string)datos.Lector["Telefono"];
                    aux.Activo = bool.Parse(datos.Lector["Activo"].ToString());

                    lista.Add(aux);
                }
                return lista;
            }
            catch (Exception ex)
            {
                throw ex;
            }
            finally
            {
                datos.cerrarConexion();
            }
        }
        public bool ExisteCuit(string cuit, int idExcluir = 0)
        {
            ConexionDatos datos = new ConexionDatos();
            try
            {
                datos.setearConsulta("SELECT COUNT (*) FROM PROVEEDORES WHERE Cuit = @Cuit AND Id != @Id");
                datos.setearParametro("@Cuit", cuit);
                datos.setearParametro("@Id", idExcluir);

                datos.ejecutarLectura();
                if(datos.Lector.Read())
                {
                    return Convert.ToInt32(datos.Lector[0]) > 0;
                }
                return false;
            }
            finally
            {
                datos.cerrarConexion();
            }
        }

        public bool existeEmail(string email, int idExcluir = 0)
        {
            ConexionDatos datos = new ConexionDatos();
            try
            {
                datos.setearConsulta("SELECT COUNT(*) FROM PROVEEDORES WHERE Email = @Email and Id != @Id");
                datos.setearParametro("@Email", email);
                datos.setearParametro("@Id", idExcluir);

                datos.ejecutarLectura();
                if (datos.Lector.Read())
                    return Convert.ToInt32(datos.Lector[0]) > 0;

                return false;
            }
            finally
            {
                datos.cerrarConexion();
            }
        }
        public void agregar(Proveedor nuevo)
        {
            if(ExisteCuit(nuevo.Cuit))
            {
                throw new Exception("Ya existe un Proveedor registrado con ese Cuit.");
            }
            if(existeEmail(nuevo.Email))
            {
                throw new Exception("Ya existe un Proveedor registrado con ese Email.");
            }

            ConexionDatos datos = new ConexionDatos();
            try
            {
                datos.setearConsulta(
                    "INSERT INTO Proveedores (RazonSocial, Cuit, Email, Telefono)" +
                    "VALUES (@razonSocial, @cuit, @email, @telefono)"
                    );

                datos.setearParametro("@razonSocial", nuevo.RazonSocial);
                datos.setearParametro("@cuit", nuevo.Cuit);
                datos.setearParametro("@email", nuevo.Email);
                datos.setearParametro("@telefono", nuevo.Telefono);

                datos.ejecutarAccion();   
            }
            catch (Exception ex)
            {
                throw ex;
            }
            finally
            {
                datos.cerrarConexion(); 
            }
        }

        public void modificar(Proveedor proveedor)
        {
            ConexionDatos datos = new ConexionDatos();
            try
            {
                datos.setearConsulta(
                    "UPDATE PROVEEDORES SET RazonSocial = @razonSocial, Cuit = @cuit, Email = @email, Telefono = @telefono, Activo = @activo WHERE Id = @id"
                );

                datos.setearParametro("@id", proveedor.Id);
                datos.setearParametro("@razonSocial", proveedor.RazonSocial);
                datos.setearParametro("@cuit", proveedor.Cuit);
                datos.setearParametro("@email", proveedor.Email);
                datos.setearParametro("@telefono", proveedor.Telefono);
                datos.setearParametro("@activo", proveedor.Activo);

                datos.ejecutarAccion();
            }
            catch (Exception ex)
            {
                throw ex;
            }
            finally
            {
                datos.cerrarConexion();
            }
        }

        public void eliminar(int id)
        {
            ConexionDatos datos = new ConexionDatos();

            try
            {
                datos.setearConsulta("DELETE FROM PROVEEDORES WHERE Id = @id");
                datos.setearParametro("@id", id);

                datos.ejecutarAccion();
            }
            catch (Exception ex)
            {
                throw ex;
            }
            finally
            {
                datos.cerrarConexion();
            }
        }
        //Eliminación Lógica (Inactivar/Reactivar)
        public void eliminarLogico(int id, bool activo = false)
        {
            ConexionDatos datos = new ConexionDatos();

            try
            {
                datos.setearConsulta("UPDATE PROVEEDORES SET Activo = @activo WHERE Id = @id");
                datos.setearParametro("@id", id);
                datos.setearParametro("@activo", activo);

                datos.ejecutarAccion();
            }
            catch (Exception ex)
            {
                throw ex;
            }
            finally
            {
                datos.cerrarConexion();
            }
        }
    }
}
