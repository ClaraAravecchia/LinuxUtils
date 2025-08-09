#!/bin/bash


main()
{
	contador=1
	clear
		
	echo "[ 0  ] Sair"
	echo "[ 1  ] Mostra o número de arquivos de uma pasta"
	echo "[ 2  ] Dar permissão de execução para um arquivo"
	echo "[ 3  ] Tirar todas as permissões de Outros de um determinado arquivo"
	echo "[ 4  ] Copiar um arquivo de um lugar para o outro"
	echo "[ 5  ] Trocar o nome de um arquivo"
	echo "[ 6  ] Criar um usuário"
	echo "[ 7  ] Apagar usuário"
    echo "[ 8  ] Listar os arquivos de uma pasta"
	echo "[ 9  ] Criar Grupo"
	echo "[ 10 ] Apagar Grupo"
	echo "[ 11 ] Mostrar IP"
    echo "[ 12 ] Atualizar Sistema"
    echo "[ 13 ] Mostrar Espaço em Disco"
    echo "[ 14 ] Concertar Erro dpkg locked by another process"
    echo "[ 15 ] Atualizar Chrome"
    
	read opcao
	case $opcao in

	0) contador=0
		exit   ;;
	1)  contaNumeroArquivos;;
	2)  permiteExecucao;;
	3)  tirarPermissoes;;
	4)  copiarArquivo;;
	5)  trocaNome;;
	6)  novoUsr;;
	7)  apagarUsr;;
	8)  listaArq;;
	9)  criarGrupo;;
	10)apagarGrupo;;
	11)mostrarIP;;
	12)atualizarSistema;;
	13)mostrarEspaco;;
	14)concertarDpkg;;
	15)atualizarChrome;;
	*) echo "Opção Inexistente";;
	
	esac
	return 0
	
}

verificaValido(){
    if $(eval test $teste $path)
    then
        echo 1
    else
        echo 0
    fi

}

contaNumeroArquivos(){
    teste="-e"
    echo "Digite o caminho do arquivo: "
    read path
    verificar=$(eval verificaValido)
    until [ $verificar -eq 1 ]
    do
        echo "Caminho Inválido"
        echo "Digite o caminho da pasta: "
        read path
        
        verificar=$(eval verificaValido)
    done

	echo "Número de arquivos em $path:" $(eval ls $path | wc -l)
}

permiteExecucao(){
	teste="-f"
    echo "Digite o caminho do arquivo: "
    read path
    verificar=$(eval verificaValido)
    until [ $verificar -eq 1 ]
    do
        echo "Arquivo não existe"
        echo "Digite o caminho do arquivo: "
        read path
        
        verificar=$(eval verificaValido)
	done

	chmod +x $path
    echo $(eval ls -l $path)
    echo "Permissão concedida."
}

tirarPermissoes(){
    teste="-f"
    echo "Digite o caminho do arquivo: "
    read path
    verificar=$(eval verificaValido)
    until [ $verificar -eq 1 ]
    do
        echo "Arquivo não existe"
        echo "Digite o caminho do arquivo: "
        read path

        verificar=$(eval verificaValido)
	done
        chmod -o $path
        echo $(eval ls -l $path)
        echo "Permissão para Outros retirada."
}

copiarArquivo(){
    teste="-f"
	echo "Digite o caminho de origem: "
	read origem
	path=$origem
	verificarOrigem=$(eval verificaValido)
	
	echo "Digite o caminho de destino: "
	read destino
	path=$destino
	verificarDestino=$(eval verificaValido)
	
	until [ $verificarOrigem -eq 1 ]
    do
        echo "Caminho $origem não existe"
        echo "Digite o caminho de origem: "
        read origem
        path=$origem
        verificarDestino=$(eval verificaValido)
        until [ $verificarDestino -eq 1 ]
        do
			echo "Caminho $destino não existe"
			echo "Digite o caminho de destino: "
            read destino
            path=$destino
            verificarDestino=$(eval verificaValido)
		done
    done
	cp -vR $origem $destino
    echo "Arquivo copiado"
}

trocaNome(){
    teste="-f"
	echo "Digite o arquivo a ser renomeado: "
	read path
	verificar=$(eval verificaValido)
	
	until [ $verificar -eq 1 ]
    do
        echo "Arquivo não existe"
        echo "Digite o arquivo a ser renomeado: "
        read path
        verificar=$(eval verificaValido)
    done
    echo "Digite o novo nome: "
    read nome
    mv $arquivo $nome
    echo "Arquivo renomeado"
}

novoUsr(){
	echo "Novo nome de usuário: "
	read usuario
	
	sudo adduser $usuario
}

apagarUsr(){
    echo "Usuários desse sistema:"
    eval getent passwd {$(awk '/^UID_MIN/ {print $2}' /etc/login.defs)..$(awk '/^UID_MAX/ {print $2}' /etc/login.defs)} | cut -d: -f1
    
    echo "O usuário a ser apagado: "
    read usuario
    
    sudo killall -u $usuario 
    sudo userdel -f $usuario  
}

listaArq(){
    teste="-d"
	echo "Digite um caminho para listagem: "
	read path
	verificar=$(eval verificaValido)
	
	until [ $verificar -eq 1 ]
    do
        echo "Caminho não existe"
        echo "Digite um caminho para listagem: "
        read path
        
        verificar=$(eval verificaValido)
    done
    ls -l $caminho

}


concertarDpkg(){
    sudo rm /var/lib/dpkg/lock
    sudo rm /var/lib/dpkg/lock-frontend
    sudo rm /var/cache/apt/archives/lock
    sudo apt update
    sudo dpkg --configure -a
}


mostrarIP(){
    echo "IP local: "
    hostname -I | cut -d' ' -f1
    echo "IP público:"
    curl ifconfig.me
}

atualizarSistema(){
    sudo apt-get update -y
    sudo apt-get upgrade -y
    sudo apt-get dist-upgrade -y 
}

mostrarEspaco(){
    echo "Espaço restante no disco:"
    df -h -x squashfs -x tmpfs
}

atualizarChrome(){
    #sudo apt update
    #wget https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
    sudo dpkg -i google-chrome-stable_current_amd64*  
    rm google-chrome-stable_current_amd64*  
    echo "Chrome atualizado!"

}

criarGrupo(){ 
    echo "Digite o nome do novo grupo"
    read grupo
    
    if [ !  $(getent group $grupo) ]
    then
        sudo addgroup $grupo
        echo "Grupo adicionado"
        groups
    else
        echo "Grupo já existe"
    fi
    
}

apagarGrupo(){
    echo "Digite o nome do grupo a ser excluido"
    read grupo
    
    if [  $(getent group $grupo) ]
    then
        sudo dellgroup $grupo
        echo "Grupo excluido"
        groups
    else
        echo "Grupo não existe"
    fi
}

main
