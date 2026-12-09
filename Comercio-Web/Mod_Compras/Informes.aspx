<%@ Page Title="Informe de Compras" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Informes.aspx.cs" Inherits="Presentacion.Mod_Compras.Informes" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">



    <!-- el camino de arriba -->
    <div class="row mb-3">
        <div class="col-12">
            <nav aria-label="breadcrumb">
                <ol class="breadcrumb mb-0">
                    <li class="breadcrumb-item text-secondary">COMPRAS</li>
                    <li class="breadcrumb-item active fw-bold text-dark" aria-current="page">Informes</li>
                </ol>
            </nav>
        </div>
    </div>

            <!-- filtros -->
        <div class="card border-0 shadow-sm mb-4">
            <div class="card-body">

                <div class="d-flex justify-content-center align-items-center mb-4">
                    <h3 class="fw-bold text-primary mb-0">Informe de Compras</h3>
                </div>

                <div class="row g-3 align-items-end">
                    <div class="col-md-4">
                        <label class="form-label fw-bold">Proveedor</label>
                        <asp:DropDownList ID="ddlProveedor" runat="server" CssClass="form-select" AppendDataBoundItems="true">
                            <asp:ListItem Text="Todos" Value="0" />
                        </asp:DropDownList>
                    </div>
                    <div class="col-md-2">
                        <label class="form-label fw-bold">Desde</label>
                        <asp:TextBox ID="txtDesde" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
                    </div>
                    <div class="col-md-2">
                        <label class="form-label fw-bold">Hasta</label>
                        <asp:TextBox ID="txtHasta" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
                    </div>
                    <div class="col-md-4 d-flex gap-2 ms-auto">
                        <asp:Button ID="btnBuscar" runat="server" Text="Filtrar" CssClass="btn btn-primary w-100" OnClick="btnBuscar_Click" />
                        <asp:Button ID="btnLimpiar" runat="server" Text="Limpiar" CssClass="btn btn-outline-secondary w-100" OnClick="btnLimpiar_Click" />
                    </div>
                </div>

                <div class="mt-3">
                    <asp:Label ID="lblError" runat="server" CssClass="alert alert-danger d-block py-2 px-3 mb-0" Visible="false"></asp:Label>
                </div>

            </div>
        </div>
            <!-- resumen -->
        <div class="row g-3 mb-4">
            <div class="col-md-6">
                <div class="card border-0 shadow-sm bg-light">
                    <div class="card-body d-flex justify-content-between align-items-center">
                        <span class="fw-bold text-secondary">Cantidad de Compras</span>
                        <asp:Label ID="lblCantidadCompras" runat="server" CssClass="fs-4 fw-bold text-dark" Text="0"></asp:Label>
                    </div>
                </div>
            </div>
            <div class="col-md-6">
                <div class="card border-0 shadow-sm bg-light">
                    <div class="card-body d-flex justify-content-between align-items-center">
                        <span class="fw-bold text-secondary">Total Comprado</span>
                        <asp:Label ID="lblTotalComprado" runat="server" CssClass="fs-4 fw-bold text-success" Text="$ 0,00"></asp:Label>
                    </div>
                </div>
            </div>
        </div>

           <!-- listado de compras -->
        <div class="card border-0 shadow-sm mb-4">
            <div class="card-body">
                <div class="table-responsive">
                    <asp:GridView ID="dgvCompras" runat="server"
                        OnSelectedIndexChanged="dgvCompras_SelectedIndexChanged"
                        AutoGenerateColumns="False"
                        CssClass="table table-hover align-middle mb-0" GridLines="None"
                        ShowHeaderWhenEmpty="True"
                        EmptyDataText="No se encontraron compras para los filtros seleccionados.">
                        <EmptyDataRowStyle CssClass="text-center py-3 text-muted" />
                        <HeaderStyle CssClass="table-info fw-bold" />
                        <Columns>
                            <asp:BoundField DataField="Fecha" HeaderText="Fecha" DataFormatString="{0:dd/MM/yyyy}" />
                            <asp:BoundField DataField="NumeroFactura" HeaderText="N° Factura" />
                            <asp:TemplateField HeaderText="Proveedor">
                                <ItemTemplate>
                                    <%# Eval("ProveedorAsociado.RazonSocial") %>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="CantidadProductos" HeaderText="Productos" />
                            <asp:BoundField DataField="Total" HeaderText="Total" DataFormatString="{0:C2}" ItemStyle-CssClass="fw-bold text-success" />
                            <asp:CommandField ShowSelectButton="true" SelectText="Ver Detalle" ControlStyle-CssClass="btn btn-sm btn-outline-primary" />
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>

  
        <!-- MODAL DETALLE DE COMPRA -->
    <div class="modal fade" id="modalDetalleCompra" tabindex="-1" aria-labelledby="modalDetalleCompraLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header bg-primary text-white">
                    <h5 class="modal-title fw-bold" id="modalDetalleCompraLabel">
                        Detalle de Compra N° <asp:Label ID="lblModalFactura" runat="server"></asp:Label>
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                </div>
                <div class="modal-body">
                    <!-- Cabecera de la compra -->
                    <div class="row mb-3 p-2 bg-light rounded">
                        <div class="col-md-6">
                            <p class="mb-0"><strong>Fecha:</strong> <asp:Label ID="lblModalFecha" runat="server"></asp:Label></p>
                        </div>
                        <div class="col-md-6">
                            <p class="mb-0"><strong>Proveedor:</strong> <asp:Label ID="lblModalProveedor" runat="server"></asp:Label></p>
                        </div>
                    </div>

                    <!-- Tabla de Productos -->
                    <div class="table-responsive">
                        <asp:GridView ID="dgvDetalleCompra" runat="server" AutoGenerateColumns="false"
                                      CssClass="table table-sm table-bordered align-middle mb-0">
                            <HeaderStyle CssClass="table-light fw-bold" />
                            <Columns>
                                <asp:TemplateField HeaderText="Producto">
                                    <ItemTemplate>
                                        <%# Eval("ProductoAsociado.Nombre") %>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:BoundField DataField="Cantidad" HeaderText="Cant." ItemStyle-CssClass="text-center" HeaderStyle-CssClass="text-center" />
                                <asp:BoundField DataField="PrecioCompra" HeaderText="Precio Unit." DataFormatString="{0:C2}" ItemStyle-CssClass="text-end" HeaderStyle-CssClass="text-end" />
                                <asp:BoundField DataField="Subtotal" HeaderText="Subtotal" DataFormatString="{0:C2}" ItemStyle-CssClass="text-end fw-bold" HeaderStyle-CssClass="text-end" />
                            </Columns>
                        </asp:GridView>
                    </div>

                    <!-- Total -->
                    <div class="d-flex justify-content-end mt-3">
                        <h4 class="fw-bold text-success mb-0">
                            Total: <asp:Label ID="lblModalTotal" runat="server"></asp:Label>
                        </h4>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cerrar</button>
                </div>
            </div>
        </div>
    </div>
</asp:Content>