// Convertir un numero entero a texto.
// El buffer recibido desde MASM debe tener 11 bytes.

char* __stdcall NumeroATexto(unsigned int numero, char* texto)
{
    int i = 10;

    texto[i] = '\0';

    do
    {
        i--;
        texto[i] = '0' + (numero % 10);
        numero = numero / 10;

    } while (numero != 0);

    return &texto[i];
}
