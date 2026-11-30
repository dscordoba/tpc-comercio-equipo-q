<%@ Page Title="Nueva Compra" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="NuevaCompra.aspx.cs" Inherits="Presentacion.Mod_Compras.NuevaCompra" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <script>
        function validarLinea() {
            const valProducto = validarRequerido(document.getElementById("ddlProducto"));
            const valCantidad = validarRequerido(document.getElementById("txtCantidad"));
            const valPrecio = validarRequerido(document.getElementById("txtPrecioCompra"));

            return valProducto && valCantidad && valPrecio;
        }

        function validarCompra() {
            const valProveedor = validarRequerido(document.getElementById("ddlProveedor"));
            const valFecha = validarRequerido(document.getElementById("txtFecha"));
            const valFactura = validarRequerido(document.getElementById("txtNumeroFactura"));

            return valProveedor && valFecha && valFactura;
        }

        function abrirConfirmarCompra() { 
            if (!validarCompra()) {
                return false;
            }

            const modalEl = document.getElementById("modalConfirmarCompra");
            const modal = bootstrap.Modal.getOrCreateInstance(modalEl);
            modal.show();

            return false
        }

        function ejecutarConfirmarCompra() { 
            const modalEl = document.getElementById("modalConfirmarCompra");
            const modal = bootstrap.Modal.getInstance(modalEl);
            if (modal) {
                modal.hide();
            }

            const btnConfirmar = document.getElementById("<%= btnConfirmarPostback.ClientID %>");
            if (btnConfirmar) { 
                btnConfirmar.click();
            }
        }
      </script>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <!-- el camino de arriba -->
    <div class="row mb-3">
        <div class="col-12">
            <nav aria-label="breadcrumb">
                <ol class="breadcrumb mb-0">
                    <li class="breadcrumb-item text-secondary">COMPRAS</li>
                    <li class="breadcrumb-item active fw-bold text-dark" aria-current="page">Nueva Compra</li>
                </ol>
            </nav>
        </div>
    </div>

    <div class="row">

        <!-- datos de la compra y producto a agregar, a la izquierda -->
        <div class="col-12 col-lg-5 mb-3">

            <div class="card shadow-sm border-0 mb-3">
                <div class="card-body p-3 p-md-4">

                    <h3 class="text-center mb-3 mb-md-4">Datos de la Compra</h3>

                    <div class="input-group mb-3">
                        <span class="input-group-text fw-bold" style="width: 110px;">Proveedor</span>
                        <asp:DropDownList ID="ddlProveedor" ClientIDMode="Static" runat="server" CssClass="form-select" AppendDataBoundItems="true">
                            <asp:ListItem Text="Seleccione un proveedor" Value="" />
                        </asp:DropDownList>
                    </div>

                    <div class="input-group mb-3">
                        <span class="input-group-text fw-bold" style="width: 110px;">Fecha</span>
                        <asp:TextBox ID="txtFecha" ClientIDMode="Static" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
                    </div>

                    <div class="input-group mb-3">
                        <span class="input-group-text fw-bold" style="width: 110px;">Nro. Factura</span>
                        <asp:TextBox ID="txtNumeroFactura" ClientIDMode="Static" runat="server" CssClass="form-control" MaxLength="8" oninput="soloAlfanumerico(this)"></asp:TextBox>
                    </div>

                </div>
            </div>

            <div class="card shadow-sm border-0">
                <div class="card-body p-3 p-md-4">

                    <h3 class="text-center mb-3 mb-md-4">Agregar Producto</h3>

                    <div class="input-group mb-3">
                        <span class="input-group-text fw-bold" style="width: 110px;">Buscar</span>
                        <input type="text" class="form-control" placeholder="Escriba para filtrar productos" oninput="filtrarDesplegable(this, 'ddlProducto');" />
                    </div>

                    <div class="input-group mb-3">
                        <span class="input-group-text fw-bold" style="width: 110px;">Producto</span>
                        <asp:DropDownList ID="ddlProducto"  ClientIDMode="Static" runat="server" CssClass="form-select" AppendDataBoundItems="true">


                            <asp:ListItem Text="Seleccione un producto" Value="" />
                        </asp:DropDownList>
                    </div>

                    <div class="input-group mb-3">
                        <span class="input-group-text fw-bold" style="width: 110px;">Cantidad</span>
                        <asp:TextBox ID="txtCantidad" ClientIDMode="Static" runat="server" CssClass="form-control" TextMode="Number" oninput="soloNumeros(this); limitarCaracteres(this, 6);"></asp:TextBox>
                    </div>

                    <div class="input-group mb-3">
                        <span class="input-group-text fw-bold" style="width: 110px;">Precio</span>
                        <asp:TextBox ID="txtPrecioCompra" ClientIDMode="Static" runat="server" CssClass="form-control"  oninput="soloDecimales(this, 8);"></asp:TextBox>
                    </div>
                    <asp:Label ID="lblError" runat="server" CssClass="text-danger fw-bold d-block mb-2" Visible="false"></asp:Label>

                    <div class="d-flex justify-content-center mt-4">
                        <asp:Button ID="btnAgregarLinea" runat="server" Text="Agregar" CssClass="btn btn-primary px-3" OnClientClick="return validarLinea();"  OnClick="btnAgregarLinea_Click" />
                    </div>

                </div>
            </div>

        </div>

        <!-- productos de la compra, a la derecha -->
        <div class="col-12 col-lg-7 mb-3">
            <div class="card shadow-sm border-0 h-100">
                <div class="card-body p-3 p-md-4">

                    <h3 class="text-center mb-3 mb-md-4">Detalle de la Compra</h3>

                    <div class="table-responsive">
                        <asp:GridView ID="dgvLineasCompra" runat="server"
                            OnRowDeleting="dgvLineasCompra_BorrarLinea"
                            AutoGenerateColumns="False"
                            ShowHeaderWhenEmpty="True"
                            EmptyDataText="Todavía no hay productos cargados"
                            EmptyDataRowStyle-CssClass="text-center text-muted py-4"
                            CssClass="table table-striped table-hover border align-middle mb-0">
                            <HeaderStyle CssClass="table-info" />
                            <Columns>
                                <asp:TemplateField HeaderText="Producto">
                                    <ItemTemplate>
                                        <%# Eval("ProductoAsociado.Nombre") %>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:BoundField DataField="Cantidad" HeaderText="Cantidad" />
                                <asp:BoundField DataField="PrecioCompra" HeaderText="Precio" />
                                <asp:BoundField DataField="Subtotal" HeaderText="Subtotal" />
                                <asp:TemplateField>
                                    <ItemTemplate>
                                        <asp:LinkButton ID="btnEliminar" runat="server" 
                                            CommandName="Delete" 
                                            CssClass="btn btn-danger btn-sm" 
                                            ToolTip="Quitar">
                                            <svg xmlns="http://w3.org" width="16" height="16" fill="currentColor" viewBox="0 0 16 16">
                                                <path d="M5.5 5.5A.5.5 0 0 1 6 6v6a.5.5 0 0 1-1 0V6a.5.5 0 0 1 .5-.5m2.5 0a.5.5 0 0 1 .5.5v6a.5.5 0 0 1-1 0V6a.5.5 0 0 1 .5-.5m3 .5a.5.5 0 0 0-1 0v6a.5.5 0 0 0 1 0z"/>
                                                <path d="M14.5 3a1 1 0 0 1-1 1H13v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V4h-.5a1 1 0 0 1-1-1V2a1 1 0 0 1 1-1H6a1 1 0 0 1 1-1h2a1 1 0 0 1 1 1h3.5a1 1 0 0 1 1 1zM4.118 4 4 4.059V13a1 1 0 0 0 1 1h6a1 1 0 0 0 1-1V4.059L11.882 4zM2.5 3h11V2h-11z"/>
                                            </svg>
                                        </asp:LinkButton>
                                    </ItemTemplate>
                                </asp:TemplateField>            
                            </Columns>
                        </asp:GridView>
                    </div>

                    <div class="input-group mt-4">
                        <span class="input-group-text fw-bold" style="width: 110px;">Total</span>
                        <asp:TextBox ID="txtTotal" runat="server" CssClass="form-control" ReadOnly="true" Disabled="true"></asp:TextBox>
                    </div>

                    <asp:Label ID="lblExito" runat="server" CssClass="text-success fw-bold d-block mt-3 text-center" Visible="false"></asp:Label>
                    <!-- botones -->
                    <div class="d-flex flex-column flex-sm-row justify-content-center gap-2 mt-4">
                        <asp:Button ID="btnConfirmar" runat="server" Text="Confirmar compra" CssClass="btn btn-primary px-3" OnClientClick="return abrirConfirmarCompra();" />
                        <asp:Button ID="btnCancelar" runat="server" Text="Cancelar" CssClass="btn btn-outline-secondary px-3" OnClick="btnCancelar_Click" />
                    </div>

                </div>
            </div>
        </div>
           
    </div>

    <div class="modal fade" id="modalConfirmarCompra" tabindex="-1" aria-labelledby="lblTituloConfirmarCompra" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title fw-bold" id="lblTituloConfirmarCompra">Confirmar compra</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                </div>
                <div class="modal-body">¿esta seguro de realizar la compra?</div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancelar</button>
                    <button type="button" class="btn btn-primary" onclick="ejecutarConfirmarCompra();">Confirmar</button>
                </div>
            </div>
        </div>
    </div>

    <!-- Boton servidor oculto que ejecuta btnConfirmarClick -->
    <asp:Button ID="btnConfirmarPostback" runat="server" CssClass="d-none" OnClick="btnConfirmar_Click" />
</asp:Content>