using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using Dominio;
using Negocio;

namespace Presentacion.Mod_Compras
{
    public partial class Informes : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!Seguridad.esAdmin(Session["SessionActiva"]))
            {
                Session.Add("error", "Se requiere permiso de administrador para acceder a esta pantalla.");
                Response.Redirect("~/Error.aspx", false);
            }

            if (!IsPostBack)
            {
                ProveedorNegocio proveedorNegocio = new ProveedorNegocio();
                List<Proveedor> proveedores = proveedorNegocio.listar();
                proveedores.Sort((a, b) => a.RazonSocial.CompareTo(b.RazonSocial));
                ddlProveedor.DataSource = proveedores;
                ddlProveedor.DataValueField = "Id";
                ddlProveedor.DataTextField = "RazonSocial";
                ddlProveedor.DataBind();

                // no se pueden elegir fechas futuras
                txtDesde.Attributes["max"] = DateTime.Today.ToString("yyyy-MM-dd");
                txtHasta.Attributes["max"] = DateTime.Today.ToString("yyyy-MM-dd");

                cargarInforme();
            }
        }

        private void cargarInforme()
        {
            try
            {
                lblError.Visible = false;

                int idProveedor = int.Parse(ddlProveedor.SelectedValue);

                // si no cargan fechas uso un rango amplio
                DateTime desde = new DateTime(2000, 1, 1);
                DateTime hasta = DateTime.Today;

                if (txtDesde.Text != "")
                    desde = DateTime.Parse(txtDesde.Text);

                if (txtHasta.Text != "")
                    hasta = DateTime.Parse(txtHasta.Text);

                if (desde > hasta)
                {
                    lblError.Text = "La fecha desde no puede ser mayor a la fecha hasta.";
                    lblError.Visible = true;
                    return;
                }

                CompraNegocio negocio = new CompraNegocio();
                List<Compra> lista = negocio.listar(idProveedor, desde, hasta);
                Session["informeCompras"] = lista;

                dgvCompras.DataSource = lista;
                dgvCompras.DataBind();

                decimal total = 0;
                foreach (Compra compra in lista)
                {
                    total += compra.Total;
                }

                lblCantidadCompras.Text = lista.Count.ToString();
                lblTotalComprado.Text = total.ToString("C");
            }
            catch (Exception)
            {
                lblError.Text = "No se pudo cargar el informe.";
                lblError.Visible = true;
            }
        }

        protected void btnBuscar_Click(object sender, EventArgs e)
        {
            cargarInforme();
        }

        protected void btnLimpiar_Click(object sender, EventArgs e)
        {
            ddlProveedor.SelectedIndex = 0;
            txtDesde.Text = string.Empty;
            txtHasta.Text = string.Empty;

            cargarInforme();
        }

        protected void dgvCompras_SelectedIndexChanged(object sender, EventArgs e)
        {
            List<Compra> lista = (List<Compra>)Session["informeCompras"];
            Compra seleccionada = lista[dgvCompras.SelectedIndex];

            lblModalFactura.Text = seleccionada.NumeroFactura;
            lblModalFecha.Text = seleccionada.Fecha.ToString("dd/MM/yyyy");
            lblModalProveedor.Text = seleccionada.ProveedorAsociado.RazonSocial;
            lblModalTotal.Text = seleccionada.Total.ToString("C2");

            dgvDetalleCompra.DataSource = seleccionada.LineasCompra;
            dgvDetalleCompra.DataBind();

            // abre el modal
            ClientScript.RegisterStartupScript(this.GetType(), "AbrirModalCompra", "abrirModalGlobal('modalDetalleCompra');", true);
        }
    }
}