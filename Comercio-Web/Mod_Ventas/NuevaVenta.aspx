<%@ Page Title="Nueva Venta" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="NuevaVenta.aspx.cs" Inherits="Presentacion.Mod_Ventas.NuevaVenta" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <script>
        function validarLineaVenta() {
            const valProducto = validarRequerido(document.getElementById("ddlProducto"));
            const txtCantidad = document.getElementById("txtCantidad");
            const valCantidad = validarRequerido(txtCantidad) && validarNumeroPositivo(txtCantidad);

            return valProducto && valCantidad;
        }
            function validarVenta() { 
            const valCliente = validarRequerido(document.getElementById("ddlCliente"));
                
            return valCliente;
        }

        function abrirConfirmacionVenta() { 
            if (!validarVenta()) { 
                return false;
            }

            const modalEl = document.getElementById("modalConfirmarVenta");
            const modal = bootstrap.Modal.getOrCreateInstance(modalEl);
            modal.show();

            return false;
        }

        function ejecutarConfirmacionVenta() { 
            const modalEl = document.getElementById("modalConfirmarVenta");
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
    
    <!-- BREADCRUMB (Ruta superior) -->
    <div class="row mb-3">
        <div class="col-12">
            <nav aria-label="breadcrumb">
                <ol class="breadcrumb mb-0">
                    <li class="breadcrumb-item text-secondary">VENTAS</li>
                    <li class="breadcrumb-item active fw-bold text-dark" aria-current="page">Nueva Venta</li>
                </ol>
            </nav>
        </div>
    </div>

    <div class="row">

        <!-- datos de la venta -->
        <div class="col-12 col-lg-5 mb-3">

            <div class="card shadow-sm border-0 mb-3">
                <div class="card-body p-3 p-md-4">

                    <h3 class="text-center mb-3 mb-md-4">Datos de la Venta</h3>

                    <div class="input-group mb-3">
                        <span class="input-group-text fw-bold" style="width: 110px;">Cliente</span>
                        <asp:DropDownList ID="ddlCliente" ClientIDMode="Static" runat="server" CssClass="form-select">
                            <asp:ListItem Text="Seleccione un cliente" Value="" />
                        </asp:DropDownList>
                        <div class="invalid-feedback">Debe seleccionar un cliente</div>
                    </div>

                    <div class="input-group mb-3">
                        <span class="input-group-text fw-bold" style="width: 110px;">Fecha</span>
                        <asp:TextBox ID="txtFecha" ClientIDMode="Static" runat="server" CssClass="form-control" TextMode="Date" ReadOnly="true" Disabled="true"></asp:TextBox>
                    </div>

                    <div class="input-group mb-3">
                        <span class="input-group-text fw-bold" style="width: 110px;">Nro. Factura</span>
                        <asp:TextBox ID="txtNumeroFactura" ClientIDMode="Static" runat="server" CssClass="form-control" ReadOnly="true" Disabled="true"></asp:TextBox>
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
                        <asp:DropDownList ID="ddlProducto" ClientIDMode="Static" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlProducto_SelectedIndexChanged">
                            <asp:ListItem Text="Seleccione un producto" Value="" />
                        </asp:DropDownList>
                        <div class="invalid-feedback">Debe seleccionar un producto</div>
                    </div>

                    <div class="input-group mb-3">
                        <span class="input-group-text fw-bold" style="width: 110px;">Cantidad</span>
                        <asp:TextBox ID="txtCantidad" ClientIDMode="Static" runat="server" CssClass="form-control" TextMode="Number" oninput="soloNumeros(this); limitarCaracteres(this, 6);"></asp:TextBox>
                        <div class="invalid-feedback">Ingrese una cantidad mayor a cero</div>
                    </div>

                    <div class="input-group mb-3">
                        <span class="input-group-text fw-bold" style="width: 110px;">Precio</span>
                        <asp:TextBox ID="txtPrecioVenta" ClientIDMode="Static" runat="server" CssClass="form-control" ReadOnly="true" Disabled="true"></asp:TextBox>
                    </div>

                    <div class="d-flex justify-content-center mt-4">
                        <asp:Button ID="btnAgregarLinea" runat="server" Text="Agregar" CssClass="btn btn-primary px-3" OnClientClick="return validarLineaVenta();" OnClick="btnAgregarLinea_Click" />
                    </div>

                    <asp:Label ID="lblError" runat="server" CssClass="text-danger fw-bold d-block text-center mt-3" Visible="false"></asp:Label>

                </div>
            </div>

        </div>

        <!-- Columna Derecha: detalle de la venta -->
        <div class="col-12 col-lg-7 mb-3">
            <div class="card shadow-sm border-0 h-100">
                <div class="card-body p-3 p-md-4 d-flex flex-column justify-content-between">

                    <div>
                        <h3 class="text-center mb-3 mb-md-4">Detalle de la Venta</h3>

                        <div class="table-responsive">
                            <asp:GridView ID="dgvLineasVenta" runat="server"
                                OnRowDeleting="dgvLineasVenta_BorrarLinea"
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
                                    <asp:BoundField DataField="PrecioUnitario" HeaderText="Precio" DataFormatString="{0:C}" />
                                    <asp:TemplateField HeaderText="Subtotal">
                                        <ItemTemplate>
                                            <%# (Convert.ToInt32(Eval("Cantidad")) * Convert.ToDecimal(Eval("PrecioUnitario"))).ToString("C") %>
                                        </ItemTemplate>
                                    </asp:TemplateField>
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
                    </div>

                    <div>
                        <div class="input-group mt-4">
                            <span class="input-group-text fw-bold" style="width: 110px;">Total</span>
                            <asp:TextBox ID="txtTotalFinal" ClientIDMode="Static" runat="server" CssClass="form-control" ReadOnly="true" Disabled="true"></asp:TextBox>
                        </div>

                        <!-- botones -->
                        <div class="d-flex flex-column flex-sm-row justify-content-center gap-2 mt-4">
                            <asp:Button ID="btnConfirmar" runat="server" Text="Confirmar venta" CssClass="btn btn-primary px-3" OnClientClick="return abrirConfirmacionVenta();" />
                            <asp:Button ID="btnCancelar" runat="server" Text="Cancelar" CssClass="btn btn-outline-secondary px-3" CausesValidation="false" OnClick="btnCancelar_Click" />
                        </div>
                    </div>

                </div>
            </div>
        </div>

    </div>

    <div class="modal fade" id="modalConfirmarVenta" tabindex="-1" aria-labelledby="lblTituloConfirmarVenta" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title fw-bold" id="lblTituloConfirmarVenta">Confirmar Venta</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                </div>
                <div class="modal-body">¿Esta seguro de realizar la venta?</div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancelar</button>
                    <button type="button" class="btn btn-primary" onclick="ejecutarConfirmacionVenta();">Confirmar</button>
                </div>
            </div>
        </div>
    </div>

    <!-- Boton servidor oculto que ejecuta btnConfirmar_Click -->
    <asp:Button ID="btnConfirmarPostback" runat="server" CssClass="d-none" OnClick="btnConfirmar_Click" />
  
</asp:Content>
