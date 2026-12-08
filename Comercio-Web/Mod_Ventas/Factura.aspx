<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Factura.aspx.cs" Inherits="Presentacion.Mod_Ventas.Factura" %>

<!DOCTYPE html>
<html lang="es">
    <head runat="server">
        <meta charset="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1.0" />
        <title>Factura - COMERCIO</title>
        <link href="~/Content/bootstrap.min.css" rel="stylesheet" runat="server" />
        <style>
            body { background-color: #dfe4eb; }
            @media print { .no-imprimir { display: none !important; } }
        </style>
    </head>
    <body class="d-flex flex-column min-vh-100">
        <form id="form1" runat="server" class="d-flex flex-column flex-grow-1">

            <!-- BARRA SUPERIOR (NAV) -->
            <nav class="navbar navbar-dark bg-dark shadow-sm no-imprimir">
                <div class="container-fluid px-3 px-md-4">
                    <a class="navbar-brand fw-bold d-flex align-items-center" href="~/Default.aspx" runat="server">
                        <svg xmlns="http://w3.org" width="22" height="22" fill="currentColor" class="bi bi-shop me-2 text-primary" viewBox="0 0 16 16" aria-hidden="true">
                            <path d="M2.97 1.35A1 1 0 0 1 3.73 1h8.54a1 1 0 0 1 .76.35l2.609 3.044A1.5 1.5 0 0 1 16 5.37v.255a2.375 2.375 0 0 1-4.25 1.458A2.37 2.37 0 0 1 9.875 8 2.37 2.37 0 0 1 8 7.083 2.37 2.37 0 0 1 6.125 8a2.37 2.37 0 0 1-1.875-.917A2.375 2.375 0 0 1 0 5.625V5.37a1.5 1.5 0 0 1 .361-.976zm1.78 4.275a1.375 1.375 0 0 0 2.75 0 .5.5 0 0 1 1 0 1.375 1.375 0 0 0 2.75 0 .5.5 0 0 1 1 0 1.375 1.375 0 1 0 2.75 0V5.37a.5.5 0 0 0-.12-.325L12.27 2H3.73L1.12 5.045A.5.5 0 0 0 1 5.37v.255a1.375 1.375 0 0 0 2.75 0 .5.5 0 0 1 1 0M1.5 8.5A.5.5 0 0 1 2 9v6h1v-5a1 1 0 0 1 1-1h3a1 1 0 0 1 1 1v5h6V9a.5.5 0 0 1 1 0v6h.5a.5.5 0 0 1 0 1H.5a.5.5 0 0 1 0-1H1V9a.5.5 0 0 1 .5-.5M4 15h3v-5H4zm5-5a1 1 0 0 1 1-1h2a1 1 0 0 1 1 1v3a1 1 0 0 1-1 1h-2a1 1 0 0 1-1-1zm3 0h-2v3h2z"/>
                        </svg>
                        COMERCIO
                    </a>
                </div>
            </nav>

            <!-- CONTENIDO CENTRAL -->
            <main class="container my-auto py-4">
                <div class="row justify-content-center">
                    <div class="col-12 col-md-10 col-lg-8">

                        <div class="d-flex justify-content-between align-items-center mb-3 no-imprimir">
                            <a href="NuevaVenta.aspx" class="btn btn-outline-dark btn-sm fw-bold px-3 rounded-pill">
                                &laquo; Volver a Nueva Venta
                            </a>
                            <button type="button" class="btn btn-primary btn-sm fw-bold px-4 rounded-pill shadow-sm" onclick="window.print();">
                                Imprimir
                            </button>
                        </div>

                        <div class="card border-0 shadow-sm p-4">
                            <div class="card-body p-0">

                                <h2>FACTURA</h2>

                                <p>Nro. de factura: <asp:Label ID="lblNumero" runat="server"></asp:Label></p>
                                <p>Fecha: <asp:Label ID="lblFecha" runat="server"></asp:Label></p>
                                <p>Cliente: <asp:Label ID="lblCliente" runat="server"></asp:Label></p>

                                <asp:GridView ID="dgvLineas" runat="server" AutoGenerateColumns="False" GridLines="Both" CellPadding="5" CssClass="table table-bordered m-0">
                                    <Columns>
                                        <asp:TemplateField HeaderText="Producto">
                                            <ItemTemplate>
                                                <%# Eval("ProductoAsociado.Nombre") %>
                                            </ItemTemplate>
                                        </asp:TemplateField>
                                        <asp:BoundField DataField="Cantidad" HeaderText="Cantidad" />
                                        <asp:BoundField DataField="PrecioUnitario" HeaderText="Precio unitario" DataFormatString="{0:C}" />
                                        <asp:TemplateField HeaderText="Subtotal">
                                            <ItemTemplate>
                                                <%# (Convert.ToInt32(Eval("Cantidad")) * Convert.ToDecimal(Eval("PrecioUnitario"))).ToString("C") %>
                                            </ItemTemplate>
                                        </asp:TemplateField>
                                    </Columns>
                                </asp:GridView>

                                <h3 class="mt-3">Total: <asp:Label ID="lblTotal" runat="server"></asp:Label></h3>

                            </div>
                        </div>

                    </div>
                </div>
            </main>

            <!-- FOOTER -->
            <footer class="sticky-footer bg-white py-3 border-top mt-auto no-imprimir">
                <div class="container my-auto">
                    <div class="copyright text-center my-auto">
                        <span class="text-muted small">&copy; <%: DateTime.Now.Year %> <strong class="text-dark">Nuestra APP WEB</strong> Todos los derechos reservados.</span>
                    </div>
                </div>
            </footer>

        </form>
        <script src="<%= ResolveUrl("~/Scripts/bootstrap.bundle.min.js") %>"></script>
    </body>
</html>