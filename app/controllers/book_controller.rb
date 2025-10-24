class BookController < ApplicationController
  def index
    @book = Book.new
  end

  def create
    @book = current_user.book.new(book_params)
    if @book.save
      service = AbacusServices.new
      prompt = <<~PROMPT
      Crie um ebook sobre #{@book.title} na área de #{@book.area}.

      Estrutura:
      1. Introdução (2 parágrafos)
      2. 3 capítulos principais (10 parágrafos cada)
      3. Conclusão (5 parágrafos)

    PROMPT
      content = service.chat(prompt)
      @book.update(content: content)

      html = render_to_string(
      template: "books/pdf_template",
      formats: [ :html ],
      locals: { book: @book, content: content },
      layout: "pdf"
    )
      pdf = Grover.new(html).to_pdf

      pdf_path = Rails.root.join("public", "pdfs", "book_#{@book.id}.pdf")
      FileUtils.mkdir_p(File.dirname(pdf_path))
      File.open(pdf_path, "wb") { |file| file << pdf }




      @book.update(
        url_pdf: "/pdfs/book_#{@book.id}.pdf"
      )

      redirect_to criar_conteudo_path, notice: "Livro criado com sucesso!"
    else
      render :index, status: :unprocessable_entity
    end
  end

  private
  def book_params  # singular
    params.require(:book).permit(:title, :content, :area)
  end
end
