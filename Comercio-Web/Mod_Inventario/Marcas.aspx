<%@ Page Title="Marcas" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Marcas.aspx.cs" Inherits="Presentacion.Mod_Inventario.Marcas" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <script>
    function validarMarca() {
        const txtDescripcion = document.getElementById("txtDescripcion");
        const valDescripcion = validarRequerido(txtDescripcion);

  
        txtDescripcion.classList.remove("is-valid");

        return valDescripcion;
    }
    </script>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <!-- el camino de arriba -->
    <div class="row mb-3">
        <div class="col-12">
            <nav aria-label="breadcrumb">
                <ol class="breadcrumb mb-0">
                    <li class="breadcrumb-item text-secondary">INVENTARIO</li>
                    <li class="breadcrumb-item active fw-bold text-dark" aria-current="page">Gestión de Marcas</li>
                </ol>
            </nav>
        </div>
    </div>

    <div class="row">

        <!-- lista de marcas, a la izquierda -->
        <div class="col-12 col-lg-7 mb-3">
            <div class="card shadow-sm border-0 h-100">
                <div class="card-body p-3 p-md-4">

                    <h3 class="text-center mb-3 mb-md-4">Listado de Marcas</h3>

                    <div class="row">
                        <div class="col-12 col-md-8 col-lg-12">
                            <asp:Panel ID="pnlFiltro" runat="server" DefaultButton="btnBuscar">
                                <div class="input-group mb-3">
                                    <span class="input-group-text fw-bold">Filtrar</span>
                                    <asp:TextBox ID="txtFiltro" runat="server" CssClass="form-control" 
                                        placeholder="Descripción..." AutoPostBack="true" 
                                        OnTextChanged="txtFiltro_TextChanged">
                                    </asp:TextBox>
                                    <asp:Button ID="btnBuscar" runat="server" OnClick="txtFiltro_TextChanged" Style="display:none;" />
                                </div>
                            </asp:Panel>
                        </div>
                    </div>

                    <div class="table-responsive">
                        <asp:GridView ID="dgvMarcas" runat="server" 
                            AutoGenerateColumns="False" 
                            DataKeyNames="Id" 
                            ShowHeaderWhenEmpty="true"
                            EmptyDataText="No se encontraron marcas."
                            EmptyDataRowStyle-CssClass="text-center text-muted py-4"
                            OnSelectedIndexChanged="dgvMarcas_SelectedIndexChanged"
                            CssClass="table table-striped table-hover border align-middle mb-0">
                            <HeaderStyle CssClass="table-info" />
                            <Columns>
                                <asp:TemplateField HeaderText="Id">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkId" runat="server"
                                            Text='<%# Eval("Id") %>'
                                            CommandName="Select"
                                            CssClass="fw-bold text-decoration-none" />
                                    </ItemTemplate>
                                </asp:TemplateField>

                                <asp:BoundField DataField="Descripcion" HeaderText="Descripción" />
                                <asp:CheckBoxField DataField="Activo" HeaderText="Activo" />
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>
            </div>
        </div>

        <!-- formulario, a la derecha -->
        <div class="col-12 col-lg-5 mb-3">
            <div class="card shadow-sm border-0">
                <div class="card-body p-3 p-md-4">

                    <h3 class="text-center mb-3 mb-md-4">Marca</h3>

                      
                    <div class="input-group mb-3">
                        <span class="input-group-text fw-bold" style="width: 110px;">Id</span>
                        <asp:TextBox ID="txtId" runat="server" CssClass="form-control" ReadOnly="true" Disabled="true"></asp:TextBox>
                    </div>

                    <div class="input-group mb-3">
                        <span class="input-group-text fw-bold" style="width: 110px;">Descripción</span>
                        <asp:TextBox ID="txtDescripcion" ClientIDMode="Static" runat="server" CssClass="form-control" MaxLength="100"></asp:TextBox>
                    </div>

                    <div class="input-group mb-3">
                        <span class="input-group-text fw-bold justify-content-center" style="width: 110px;">Activo</span>

                        <div class="form-control bg-white d-flex align-items-center justify-content-center gap-3">

                            <div id="divRbActivoSi" runat="server" class="form-check form-check-inline mb-0 d-flex align-items-center">
                                <asp:RadioButton ID="rbActivoSI" runat="server" GroupName="rbGrupoActivo" Checked="true" Enabled="false" />
                                <label class="form-check-label ms-2" for="<%= rbActivoSI.ClientID %>">
                                    <span class="badge bg-success px-2 py-1" style="font-size: 0.75rem; font-weight: 600;">SI</span>
                                </label>
                            </div>

                            <div id="divRbActivoNo" runat="server" class="form-check form-check-inline mb-0 d-flex align-items-center">
                                <asp:RadioButton ID="rbActivoNO" runat="server" GroupName="rbGrupoActivo" Enabled="false" />
                                <label class="form-check-label ms-2" for="<%= rbActivoNO.ClientID %>">
                                    <span class="badge bg-danger px-2 py-1" style="font-size: 0.75rem; font-weight: 600;">NO</span>
                                </label>
                            </div>

                        </div>
                    </div>
                    <asp:Label ID="lblError" runat="server" CssClass="text-danger fw-bold d-block mb-2" Visible="false"></asp:Label>
                        
                    <!-- botones -->
                    <div class="d-flex flex-column flex-sm-row justify-content-center gap-2 mt-4">
                        <asp:Button ID="btnGrabar" runat="server" Text="Grabar" CssClass="btn btn-primary px-3" OnClientClick="return validarMarca();" OnClick="btnGrabar_Click" />
                        <asp:Button ID="btnInactivar" runat="server" Text="Inactivar" CssClass="btn btn-outline-warning px-3" CausesValidation="false" OnClick="btnInactivar_Click" />
                        <asp:Button ID="btnCancelar" runat="server" Text="Cancelar" CssClass="btn btn-outline-secondary px-3" OnClick="btnCancelar_Click" />
                    </div>

                </div>
            </div>
        </div>

    </div>

</asp:Content>