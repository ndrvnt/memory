## Memory in Haxe

Per testare un linguaggio e/o una libreria solitamente realizzo un **Memory Game**

Questa e' la mia versione (semplice) realizzata con **Haxe** e **Heaps**

Per testare il codice:

Crea una cartella nella root del progetto dal nome **.vscode** e dentro crea un file dal nome **launch.json**

Nel file incolla il seguente codice:
```json
{
	"version": "0.2.0",
	"configurations": [
		{
			"type": "chrome",
			"request": "launch",
			"name": "Launch Chrome against localhost",
			"url": "file://${workspaceFolder}/index.html",
			"webRoot": "${workspaceFolder}",
			"preLaunchTask": {
				"type" : "haxe",
				"args" : "active configuration"
			}
		}
	]
}
```