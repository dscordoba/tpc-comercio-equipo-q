using Dominio;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Mail;
using System.Text;
using System.Threading.Tasks;

namespace Negocio
{
    public class EmailServices
    {
        private MailMessage email;
        private SmtpClient server;

         public EmailServices()
        {
            server = new SmtpClient();
            server.Host = "sandbox.smtp.mailtrap.io";
            server.Port = 2525; 
            server.UseDefaultCredentials = false;
            server.Credentials = new NetworkCredential("d1d2fb7ba7a618", "0fd93d8f114d2c");            
            server.EnableSsl = true;
        }

        public void armarCorreo(string emailDestino, string nombreCliente, Venta venta)
        {
            email = new MailMessage();
            email.From = new MailAddress("noresponder@comercio.com");
            email.To.Add(emailDestino);
            email.Subject = $"Factura de Compra N° {venta.NumeroFactura} - COMERCIO S.A.";
            email.IsBodyHtml = true;

            // Filas de artículos comprados
            string filasProductos = string.Empty;
            foreach (DetalleVenta item in venta.LineasVenta)
            {
                decimal subtotal = item.Cantidad * item.PrecioUnitario;
                filasProductos += $@"
                    <tr>
                        <td style='padding: 8px; border-bottom: 1px solid #eee;'>{item.ProductoAsociado.Nombre}</td>
                        <td style='padding: 8px; border-bottom: 1px solid #eee; text-align: center;'>{item.Cantidad}</td>
                        <td style='padding: 8px; border-bottom: 1px solid #eee; text-align: right;'>{item.PrecioUnitario.ToString("C")}</td>
                        <td style='padding: 8px; border-bottom: 1px solid #eee; text-align: right;'>{subtotal.ToString("C")}</td>
                    </tr>";
            }
            
            // Cliente: nombre y apellido sin ","
            string nyaCliente = nombreCliente.Contains(",") ? string.Join(" ", nombreCliente.Split(',').Select(s => s.Trim()).Reverse()) : nombreCliente;

            // Cuerpo del correo 
            email.Body = $@"
                <div style='font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; border: 1px solid #e0e0e0; padding: 20px; border-radius: 8px;'>
                    <h2 style='color: #0056b3; border-bottom: 2px solid #0056b3; padding-bottom: 10px; margin-top: 0;'>¡Gracias por tu compra!</h2>
        
                    <p style='font-size: 15px; color: #333; margin-bottom: 5px;'><strong>Hola {nyaCliente},</strong></p>
                    <p style='font-size: 15px; color: #333; margin-top: 0;'>Te acercamos el comprobante y detalle de tu compra.</p>
        
                    <div style='background-color: #f9f9f9; padding: 12px; border-radius: 6px; margin-top: 15px; margin-bottom: 20px;'>
                        <p style='margin: 0 0 5px 0;'><strong>Factura N°:</strong> {venta.NumeroFactura}</p>
                        <p style='margin: 0;'><strong>Fecha:</strong> {venta.Fecha.ToString("dd/MM/yyyy HH:mm")}</p>
                    </div>

                    <table style='width: 100%; border-collapse: collapse; margin-bottom: 20px;'>
                        <thead>
                            <tr style='background-color: #f2f2f2;'>
                                <th style='padding: 8px; text-align: left; border-bottom: 2px solid #ddd;'>Producto</th>
                                <th style='padding: 8px; text-align: center; border-bottom: 2px solid #ddd;'>Cant.</th>
                                <th style='padding: 8px; text-align: right; border-bottom: 2px solid #ddd;'>Precio Unit.</th>
                                <th style='padding: 8px; text-align: right; border-bottom: 2px solid #ddd;'>Subtotal</th>
                            </tr>
                        </thead>
                        <tbody>
                            {filasProductos}
                        </tbody>
                    </table>

                    <h3 style='text-align: right; color: #0056b3; margin-top: 10px; margin-bottom: 30px;'>Total Final: {venta.TotalFinal.ToString("C")}</h3>
        
                    <p style='font-size: 15px; color: #333; margin-top: 20px; margin-bottom: 30px;'>
                        Saludos cordiales,<br>
                        <strong>Comercio S.A.</strong>
                    </p>

                    <p style='font-size: 12px; color: #777; text-align: center; border-top: 1px solid #eeeeee; padding-top: 15px;'>
                        Este correo fue enviado de forma automática. Por favor, no responder.
                    </p>
                </div>"
            ;
        }

        public void enviarCorreo()
        {
            try
            {
                if (email != null)
                {
                    server.Send(email);
                }
            }
            catch (Exception ex)
            {
                throw new Exception("Error al enviar la factura por correo: " + ex.Message);
            }
        }
    }
}
